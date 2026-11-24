"""Measure full-size FitAI renders and visible Figma layers and refresh pairwise comparison reports."""
import gzip
import json
import math
import sys
from pathlib import Path
from io import BytesIO
from zipfile import ZipFile

import numpy as np
from PIL import Image

from golden_report import CHANNEL_TOLERANCE, FIGMA_LIMIT_PCT, premultiplied, render

ROOT = Path(__file__).resolve().parents[1]
FIXTURES = ROOT / 'test/uikit/fixtures'
GOLDENS = ROOT / 'test/uikit/.goldens'
OUT = GOLDENS / 'audit'


def load_pixels(path, size):
    with Image.open(path) as image:
        if image.size != size:
            raise ValueError(f'{path.name} {image.size} ≠ {size}')
        return premultiplied(image)


def measure(delta):
    peak = delta.max(axis=2)
    total = peak.size
    changed = int(np.count_nonzero(peak > CHANNEL_TOLERANCE))
    strict = int(np.count_nonzero(peak))
    return dict(pixels=total, changed_px=changed, strict_px=strict,
                error=round(100 * changed / total, 4), strict=round(100 * strict / total, 4),
                gt16=round(100 * np.count_nonzero(peak > 16) / total, 4),
                mae=round(float(delta[:, :, :3].mean()), 4),
                passed=100 * changed <= FIGMA_LIMIT_PCT * total)


def layer_bounds(rect, size):
    x, y, w, h = rect
    if w <= 0 or h <= 0:
        return None
    left, top = max(0, math.floor(x)), max(0, math.floor(y))
    right, bottom = min(size[0], math.ceil(x+w)), min(size[1], math.ceil(y+h))
    if right > left and bottom > top:
        return np.s_[top:bottom, left:right]
    return None


def inspect(case, manifest):
    directory = GOLDENS / 'pages' / case['page']
    deltas = {}
    errors = {}
    regression = None
    size = tuple(math.ceil(v) for v in manifest['size'])
    for mode, scenario in [('styled', case['scenario']), ('flat', case['flat'])]:
        try:
            current = load_pixels(directory / f'{scenario}_flutter.png', size)
            figma = load_pixels(directory / f'{scenario}_figma.png', size)
            deltas[mode] = np.abs(current - figma)
            comparison = directory / f'{scenario}_comparison.png'
            sidecar = comparison.with_suffix('.json')
            newest_input = max((directory / f'{scenario}_{suffix}.png').stat().st_mtime_ns for suffix in ('flutter','figma'))
            if any(not p.exists() or p.stat().st_mtime_ns < newest_input for p in (comparison, sidecar)):
                render(comparison)
            if mode == 'flat':
                with Image.open(directory / f'{scenario}_regression.png') as control, \
                     Image.open(directory / f'{scenario}_flutter.png') as capture:
                    if control.size != size:
                        raise ValueError(f'{scenario} control {control.size} ≠ {size}')
                    regression = np.any(np.asarray(capture.convert('RGBA')) !=
                                        np.asarray(control.convert('RGBA')), axis=2)
        except (ValueError, OSError) as exc:
            errors[mode] = case.get('blocked') or str(exc).replace(str(GOLDENS) + '/', '')
    rows, paths = [], {}
    for node, parent, name, kind, x, y, w, h, cx, cy, cw, ch, value in manifest['rows']:
        label = name if value is None or value == name else f'{name} «{value}»'
        path = paths[node] = f'{paths[parent]} / {label}' if parent else label
        region = layer_bounds([cx, cy, cw, ch], size)
        row = dict(id=node, path=path, kind=kind, bounds=[x,y,w,h], visible=[cx,cy,cw,ch])
        if region is not None:
            row.update({mode: measure(diff[region]) for mode, diff in deltas.items()})
            if regression is not None:
                row['regression_px'] = int(np.count_nonzero(regression[region]))
        else:
            row['unmeasured'] = 'За пределами клипа или нулевая площадь геометрических границ'
        rows.append(row)
    return dict(**case, size=size, errors=errors, layers=rows)


def write_html(results):
    # Embed JSON for a self-contained, searchable local report (no fetch on file://).
    payload = json.dumps(results, ensure_ascii=False, separators=(',', ':')).replace('<', r'\u003c')
    html = """<!doctype html><html lang="ru"><meta charset="utf-8"><title>FitAI · Аудит слоёв</title>
<style>body{font:15px system-ui;margin:24px;color:#211e19}header{position:sticky;top:0;background:white;padding:8px 0}table{border-collapse:collapse;width:100%}th,td{padding:5px 8px;text-align:left;border-bottom:1px solid #ddd}th{background:#eee}.bad{background:#fff0cc}input{width:35em;max-width:95vw}small{display:block;color:#615950}td{font-variant-numeric:tabular-nums}button{margin:0 .4em}</style>
<h1>FitAI · Экранные состояния и слои</h1>
<p>Сравнение при 1×. Для каждого режима приведены доля и число пикселей с Δ канала &gt;2, строгая разница, RGB MAE и доля с Δ&gt;16. Знаменатель — видимая часть слоя с учётом клипа родителей. Области вложенных слоёв пересекаются.</p>
<header><select id="page"><option value="">Все экраны</option></select> <input id="search" type="search" placeholder="Экран, название, значение, ID или путь"><label> <input style="width:auto" type="checkbox" id="bad"> Только выше 10%</label>
<p><button id="prev">Назад</button><button id="next">Далее</button><span id="count"></span></p></header>
<table><thead><tr><th>Слой / ID</th><th>x, y, w, h</th><th>Оформление</th><th>Плоский</th><th>Контроль, px</th></tr></thead><tbody></tbody></table>
<script type="application/json" id="data">PAYLOAD</script><script>
const [page,search,bad,count,prev,next]=['page','search','bad','count','prev','next'].map(id=>document.getElementById(id));
const cases=JSON.parse(document.getElementById('data').textContent), all=[];
for(const c of cases){page.add(new Option(c.node+' · '+c.scenario,c.node));for(const r of c.layers)all.push([c,r])}
let n=0;const limit=100;function cell(tr,s){const td=tr.insertCell();td.textContent=s;return td}
function draw(){const q=search.value.toLowerCase();const rows=all.filter(([c,r])=>(!page.value||page.value===c.node)&&
(!bad.checked||r.flat?.passed===false||r.styled?.passed===false)&&[c.node,c.scenario,r.id,r.path].join(' ').toLowerCase().includes(q));
n=Math.max(0,Math.min(n,Math.ceil(rows.length/limit)-1));count.textContent=rows.length+' строк · страница '+(n+1);const tb=document.querySelector('tbody');tb.replaceChildren();
for(const [c,r] of rows.slice(n*limit,(n+1)*limit)){const tr=tb.insertRow();const td=cell(tr,r.path);td.appendChild(document.createElement('small')).textContent=c.scenario+' · '+r.id+' · '+r.kind;
cell(tr,r.bounds.join(', '));for(const mode of ['styled','flat']){const m=r[mode];const t=cell(tr,m?m.error.toFixed(2)+'% · '+m.changed_px+'/'+m.pixels:'—');if(m){t.className=m.passed?'':'bad';t.appendChild(document.createElement('small')).textContent='Строго '+m.strict+'%, MAE '+m.mae+', >16: '+m.gt16+'%'}else t.title=c.errors[mode]||r.unmeasured}cell(tr,r.regression_px??'—')}}
for(const e of [page,search,bad])e.oninput=()=>{n=0;draw()};prev.onclick=()=>{n--;draw()};next.onclick=()=>{n++;draw()};draw()</script>"""
    (OUT/'layers.html').write_text(html.replace('PAYLOAD', payload))


def component_index():
    """Use only standalone reference PNGs for components captured in this checkout."""
    results = []
    archive_paths = sorted(GOLDENS.glob('.components-before-review-*.zip'))
    from contextlib import ExitStack
    with ExitStack() as stack:
        archives = [stack.enter_context(ZipFile(p)) for p in archive_paths]
        for actual in sorted((GOLDENS/'components').glob('*/*_flutter.png')):
            ref = actual.with_name(actual.name.replace('_flutter.png', '_figma.png'))
            scenario = actual.name.removesuffix('_flutter.png')
            entry = {'widget': actual.parent.name, 'scenario': scenario, 'capture': str(actual.relative_to(GOLDENS))}
            if ref.is_file():
                source = ref
                entry['reference'] = str(ref.relative_to(GOLDENS))
                comparison = ref.with_name(f'{scenario}_comparison.png')
                newest = max(actual.stat().st_mtime_ns, ref.stat().st_mtime_ns)
                if any(not p.exists() or p.stat().st_mtime_ns < newest
                       for p in (comparison, comparison.with_suffix('.json'))):
                    render(comparison)
            else:
                member = ref.relative_to(GOLDENS).as_posix()
                archive = next((a for a in archives if member in a.namelist()), None)
                if archive is None:
                    results.append(entry)
                    continue
                entry['reference'] = f'{Path(archive.filename).name}/{member}'
                source = BytesIO(archive.read(member))
            with Image.open(source) as design, Image.open(actual) as capture:
                entry.update(size=design.size, capture_size=capture.size)
                if design.size == capture.size:
                    entry.update(measure(np.abs(premultiplied(design)-premultiplied(capture))))
            results.append(entry)
    (OUT/'components.json').write_text(json.dumps(results, ensure_ascii=False, indent=2))
    lines = ['# Самостоятельные сценарии компонентов', '',
             'Замеры используют актуальный Flutter-кадр и существующий PNG из каталога компонента или из локального архива. Некоторые автономные эталоны относятся к предыдущей палитре. Полный путь эталона доступен в [JSON](components.json).', '',
             '| Компонент | Сценарий | Размер | Δ>2, px | Ошибка | Строго | RGB MAE | Δ>16 |',
             '|---|---|---:|---:|---:|---:|---:|---:|']
    for row in results:
        name = f"[{row['scenario']}](../{row['capture']})"
        if 'error' in row:
            w,h = row['size']
            lines.append(f"| {row['widget']} | {name} | {w}×{h} | {row['changed_px']} | {row['error']:.2f}% | {row['strict']:.2f}% | {row['mae']:.2f} | {row['gt16']:.2f}% |")
        else:
            lines.append(f"| {row['widget']} | {name} | — | — | {'Разные размеры' if 'size' in row else 'Эталон отсутствует'} | — | — | — |")
    (OUT/'components.md').write_text('\n'.join(lines)+'\n')


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    with gzip.open(FIXTURES/'screen_layers.json.gz', 'rt') as handle:
        manifests = json.load(handle)
    cases = json.loads((FIXTURES/'screen_scenarios.json').read_text())
    if set(manifests) != {c['node'] for c in cases}:
        raise ValueError('Screen registry and Figma node inventory disagree')
    results = [inspect(case, manifests[case['node']]) for case in cases]
    (OUT/'layers.json').write_text(json.dumps(results, ensure_ascii=False, separators=(',', ':')))
    write_html(results)
    component_index()
    failures = 0
    lines = ['# Реестр макетов Flows', '', '[Поиск по всем слоям](layers.html) · [JSON](layers.json)', '',
             '| Узел Figma | Экран и состояние | Flutter-сценарий | Владелец | Оформление | Плоский | Контроль, px | Слои >10%¹ |',
             '|---|---|---|---|---:|---:|---:|---:|']
    for c in results:
        root = c['layers'][0]
        over = [sum(mode in r and not r[mode]['passed'] for r in c['layers']) for mode in ('styled','flat')]
        def score(mode):
            if mode not in root: return '—'
            name = c['scenario' if mode=='styled' else 'flat']
            return f"[{root[mode]['error']:.2f}%](../pages/{c['page']}/{name}_comparison.png)"
        layer_score = f'{over[0]} / {over[1]}' if 'styled' in root or 'flat' in root else '—'
        lines.append(f"| [{c['node']}](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id={c['node'].replace(':','-')}) | {root['path']} | `{c['scenario']}` | {c['owner']} | {score('styled')} | {score('flat')} | {root.get('regression_px','—')} | {layer_score} |")
        failures += bool(c['errors'] or root.get('regression_px') or any(not root.get(m, {}).get('passed') for m in ('styled','flat')))
    lines += ['', '¹ Число областей выше порога в оформленном и плоском кадрах соответственно. Вложенная область может превысить порог при успешном сравнении всего кадра.']
    for c in results:
        if c.get('blocked'):
            lines += ['', f"- {c['node']} — {c['blocked']}"]
            continue
        for mode, reason in c['errors'].items():
            lines += ['', f"- {c['scenario']} ({mode}) — {reason}"]
    (OUT/'screens.md').write_text('\n'.join(lines)+'\n')
    print(f"{len(results)} screens, {sum(len(c['layers']) for c in results)} layer entries, {failures} screens requiring review")
    return int(bool(failures))


if __name__ == '__main__':
    sys.exit(main())
