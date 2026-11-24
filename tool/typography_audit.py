"""Compare resolved Flutter text runs with Figma ranges across the Flows board."""
import argparse
import collections
import gzip
import json
import math
import re
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TEST = ROOT / 'test/uikit'
OUT = TEST / '.goldens/audit'
CAPTURES = OUT / 'typography'
FIXTURES = TEST / 'fixtures'


def normalize(value):
    return ''.join(unicodedata.normalize('NFKC', value).lower().split())


def style_rows():
    export = json.loads((FIXTURES / 'figma_text_styles.json').read_text())
    with gzip.open(FIXTURES / 'screen_layers.json.gz', 'rt') as stream:
        trees = json.load(stream)
    for case in json.loads((FIXTURES / 'screen_scenarios.json').read_text()):
        node = case['node']
        layers = [r for r in trees[node]['rows'] if r[3] == 'TEXT']
        frame = export['frames'][node]
        fingerprint = 0
        for char in '|'.join(r[0] for r in layers):
            fingerprint = (31 * fingerprint + ord(char)) % 2**32
        if fingerprint != frame['hash'] % 2**32 or len(layers) != len(frame['rows']):
            raise ValueError(f'Text layer order changed for {node}')
        rows = []
        for layer, indices in zip(layers, frame['rows']):
            value = layer[-1] or ''
            encoded = value.encode('utf-16-le')
            ranges = [(0, len(encoded) // 2, indices)] if isinstance(indices, int) else indices
            for start, end, idx in ranges:
                family, weight, size, fills, opacity, face = export['styles'][idx]
                rows.append(dict(node=layer[0], label=layer[2], text=encoded[2*start:2*end].decode('utf-16-le'),
                                 bounds=layer[4:8], visible=layer[10] > 0 and layer[11] > 0,
                                 expected=dict(family=family, weight=weight, size=size, fills=fills,
                                               opacity=opacity, face=face)))
        yield case, rows


def center(rect):
    x, y, w, h = rect
    return x+w/2, y+h/2


def load_bindings():
    bindings = {}
    for path in sorted(FIXTURES.glob('typography_bindings_*.json')):
        for scenario, node, value in json.loads(path.read_text()):
            key = (scenario, node)
            if key in bindings:
                raise ValueError(f'Duplicate typography binding for {key}')
            bindings[key] = value
    return bindings


def compare(case, rows, bindings, captures):
    source = captures / (case['scenario'] + '.json')
    actual = json.loads(source.read_text()) if source.exists() else []
    candidates = []
    # The absent Program section moves Home's list as a unit. Its heading is
    # a stable anchor; the fixed navigation and hero stay in screen coordinates.
    home_start = None
    home_offset = 0
    if case['scenario'] in ('home_ready', 'home_done'):
        heading = next((r for r in rows if normalize(r['text']) == 'thisweek'), None)
        rendered = next((r for r in actual if normalize(r['text']) == 'thisweek'), None)
        if heading and rendered:
            home_start = heading['bounds'][1]
            home_offset = rendered['bounds'][1] - home_start

    for i, r in enumerate(rows):
        r['status'] = 'unmatched'
        if not r['visible'] or not normalize(r['text']):
            r['status'] = 'outside' if not r['visible'] else 'whitespace'
            continue
        if not source.exists():
            r['status'] = 'no capture'
            continue
        value = bindings.get((case['scenario'], r['node']))
        for j, run in enumerate(actual):
            if normalize(value if value is not None else r['text']) != normalize(run['text']):
                continue
            ex, ey = center(r['bounds'])
            ax, ay = center(run['bounds'])
            # Figma often gives single-line labels a full column width.
            dx = max(0, abs(ax-ex) - abs(r['bounds'][2]-run['bounds'][2])/2)
            expected_y = ey
            if home_start is not None and r['bounds'][1] >= home_start and normalize(r['text']) not in ('workout', 'journal', 'progress', 'profile'):
                expected_y += home_offset
            dy = abs(ay-expected_y)
            if (dx <= 24 and dy <= 20) or (value is not None and dx <= 120 and dy <= 100):
                candidates.append((math.hypot(dx, dy), i, j))
    used = set()
    for _, i, j in sorted(candidates):
        r = rows[i]
        if j in used or 'actual' in r:
            continue
        used.add(j)
        run = actual[j]
        r['actual'] = run
        r['binding'] = 'reviewed role' if (case['scenario'], r['node']) in bindings else 'text and position'
        style = r['expected']
        diff = []
        if normalize(style['family']) != normalize(run['family'] or ''):
            diff.append('family')
        for key in ('weight', 'size'):
            if run[key] is None or not math.isclose(style[key], run[key], abs_tol=.005):
                diff.append(key)
        fills = style['fills']
        if len(fills) == 1 and fills[0].startswith('#') and run['argb'] is not None:
            color = run['argb']
            rgba = f'#{color & 0xffffff:06x}{color >> 24:02x}'
            if rgba != fills[0]:
                diff.append('color')
        else:
            diff.append('paint unverified')
        if abs(style['opacity'] - run['opacity']) > 1/255:
            diff.append('ancestor opacity')
        r['differences'] = diff
        r['status'] = 'mismatch' if diff else 'match'
    return actual


def report_fonts(captures, output):
    from fontTools.ttLib import TTFont

    bundle = ROOT / 'build/unit_test_assets'
    manifest = json.loads((bundle / 'FontManifest.json').read_text())
    fonts = collections.defaultdict(list)
    for group in manifest:
        for entry in group['fonts']:
            with TTFont(bundle / entry['asset']) as font:
                weight = font['OS/2'].usWeightClass
                axis = next((a for a in font['fvar'].axes if a.axisTag == 'wght'), None) if 'fvar' in font else None
                fonts[group['family']].append((axis.minValue if axis else weight,
                                               axis.maxValue if axis else weight,
                                               font.getBestCmap(), entry['asset']))
    states = set(re.findall(r'/([^/()]+)_flutter\.png', (TEST/'unreferenced_states.md').read_text()))
    lines = ['# Шрифты в сборке Flutter', '',
             'Проверены реальные файлы FontManifest тестовой сборки, OS/2, диапазон оси wght и cmap. Для каждого символа проверяется наличие в основном семействе и в явно перечисленных fallback. Для системного fallback конкретный шрифт зависит от платформы.', '',
             '| Семейство | Доступный вес | Файл сборки |', '|---|---|---|']
    for family, faces in fonts.items():
        for low, high, _, path in faces:
            lines.append(f'| {family} | {low:g}–{high:g} | {path} |')
    external = collections.defaultdict(set)
    fallback_used = collections.defaultdict(set)
    missing_weights = set()
    measured_states = {}
    for path in sorted(captures.glob('*.json')):
        runs = json.loads(path.read_text())
        if path.stem in states:
            measured_states[path.stem] = len(runs)
        for run in runs:
            family, weight = run['family'], run['weight']
            choices = [family, *(run.get('fallback') or [])]
            if not any(low <= weight <= high for low, high, _, _ in fonts.get(family, [])):
                missing_weights.add((str(family), weight, path.stem))
            for char in set(run['text']):
                if not char.isprintable() or char.isspace():
                    continue
                for choice in choices:
                    if any(ord(char) in cmap for _, _, cmap, _ in fonts.get(choice, [])):
                        if choice != family:
                            fallback_used[(str(family), choice)].add(char)
                        break
                else:
                    external[(str(family), path.stem)].add(char)
    lines += ['', '## Покрытие дополнительных состояний', '',
              f'Доступен текстовый снимок для {len(measured_states)} из {len(states)} состояний без макета. '
              'Количество диапазонов включает подписи и иконки шрифтов.', '',
              '| Сценарий | Диапазоны Flutter |', '|---|---:|']
    for state in sorted(states):
        lines.append(f"| {state} | {measured_states.get(state, 'Снимок отсутствует')} |")
    lines += ['', '## Резервные шрифты', '']
    for (family, choice), chars in sorted(fallback_used.items()):
        lines.append(f"- {family} → {choice}: {''.join(sorted(chars))}")
    for (family, scenario), chars in sorted(external.items()):
        lines.append(f"- Системный fallback: {scenario}, {family}, {''.join(sorted(chars))}")
    for family, weight, scenario in sorted(missing_weights):
        lines.append(f"- Вес вне упакованных начертаний: {scenario}, {family} {weight:g}.")
    (output/'font_bundle.md').write_text('\n'.join(lines)+'\n')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--captures', type=Path, default=CAPTURES)
    parser.add_argument('--output', type=Path, default=OUT)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    bindings = load_bindings()
    result = []
    lines = ['# Шрифты, начертания, кегль и цвет текста', '',
             'Прямое сравнение свойств диапазонов Figma и Flutter при DPR 1. Для сопоставления используются текст и положение. Цвет указан в sRGB, прозрачность предков проверяется отдельно. Строки вне допуска координат, текст в изображениях и несовпадающие данные требуют ручной проверки. Совпадение свойств не доказывает пиксельного совпадения глифов.', '',
             '| Узел | Сценарий | Диапазоны | Совпали | Отличаются | Без пары | Вне клипа / пробелы |',
             '|---|---|---:|---:|---:|---:|---:|']
    for case, rows in style_rows():
        compare(case, rows, bindings, args.captures)
        counts = collections.Counter(r['status'] for r in rows)
        lines.append(f"| {case['node']} | {case['scenario']} | {len(rows)} | {counts['match']} | {counts['mismatch']} | {counts['unmatched']+counts['no capture']} | {counts['outside']+counts['whitespace']} |")
        result.append(dict(**case, text=rows))
    (args.output/'typography.json').write_text(json.dumps(result, ensure_ascii=False))
    lines += ['', '[Все строки, ожидаемые и фактические свойства, координаты и расхождения](typography.json)']
    lines += ['', '[Шрифты в сборке и состояния без макета](font_bundle.md)', '',
              '## Оставшиеся отличия свойств', '',
              '| Сценарий | Figma ID | Текст | Свойство | Figma | Flutter |', '|---|---|---|---|---|---|']
    for case in result:
        for row in case['text']:
            if row['status'] != 'mismatch':
                continue
            expected, actual = row['expected'], row['actual']
            for key in row['differences']:
                if key == 'color':
                    color = actual['argb']
                    left, right = ', '.join(expected['fills']), f'#{color & 0xffffff:06x}{color >> 24:02x}'
                else:
                    field = 'opacity' if key == 'ancestor opacity' else key
                    left, right = expected.get(field), actual.get(field)
                lines.append(f"| {case['scenario']} | {row['node']} | {row['text'].replace(chr(10), ' ')} | {key} | {left} | {right} |")
    report_fonts(args.captures, args.output)
    (args.output/'typography.md').write_text('\n'.join(lines)+'\n')


if __name__ == '__main__':
    main()
