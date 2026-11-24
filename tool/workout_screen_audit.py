"""Compare every visible Figma layer in the styled and flat workout screen captures."""
import argparse
import json
import math
from html import escape
from pathlib import Path

import numpy as np
from PIL import Image

from golden_report import CHANNEL_TOLERANCE, passes_figma_limit, premultiplied, visual_error_pct


ROOT = Path(__file__).resolve().parents[1]
LAYERS = ROOT / 'test/uikit/fixtures/workout_screen_layers.json'
DIRECTORY = ROOT / 'test/uikit/.goldens/pages/WorkoutListView'


def read_image(path, expected_size):
    with Image.open(path) as image:
        if image.size != expected_size:
            raise ValueError(f'{path}: expected {expected_size}, got {image.size}')
        return premultiplied(image)


def metrics(delta):
    peak = delta.max(axis=2)
    return {
        'visual_error_pct': visual_error_pct(peak),
        'figma_passed': passes_figma_limit(peak),
        'pixels': peak.size,
        'different_px': int(np.count_nonzero(peak)),
        'strict_pct': round(100 * np.count_nonzero(peak) / peak.size, 4),
        'gt16_pct': round(100 * np.count_nonzero(peak > 16) / peak.size, 4),
        'rgb_mae': round(float(delta[:, :, :3].mean()), 4),
    }


def analyze(directory, manifest):
    size = tuple(manifest['frame'])
    differences = {}
    for mode in ('styled', 'flat'):
        reference = read_image(directory / f'workout_{mode}_figma.png', size)
        current = read_image(directory / f'workout_{mode}_flutter.png', size)
        differences[mode] = np.abs(reference - current)
        if mode == 'flat':
            baseline = read_image(directory / 'workout_flat_regression.png', size)
            regression = np.any(current != baseline, axis=2)
    paths = {}
    results = []
    for node, parent, name, kind, x, y, w, h, gradient, stroke in manifest['nodes']:
        label = manifest['text_overrides'].get(node)
        display = f'{name} «{label}»' if label is not None else name
        path = paths[node] = [*paths[parent], display] if parent else [display]
        left, top = max(0, math.floor(x)), max(0, math.floor(y))
        right = min(size[0], max(left + 1, math.ceil(x + w)))
        bottom = min(size[1], max(top + 1, math.ceil(y + h)))
        if right <= left or bottom <= top:
            raise ValueError(f'Layer outside the capture: {node}')
        area = np.s_[top:bottom, left:right]
        results.append({
            'id': node, 'parent': parent, 'path': path, 'type': kind,
            'bounds_xywh': [x, y, w, h], 'gradient': gradient or stroke,
            **{mode: metrics(delta[area]) for mode, delta in differences.items()},
            'regression_px': int(np.count_nonzero(regression[area])),
        })
    return results


def write_html(path, results):
    body = []
    for row in results:
        name = escape(' / '.join(row['path'][1:]) or row['path'][0])
        node = escape(row['id'])
        cells = []
        for mode in ('styled', 'flat'):
            for metric in ('visual_error_pct', 'strict_pct', 'gt16_pct', 'rgb_mae'):
                value = row[mode][metric]
                style = ' class="review"' if metric == 'visual_error_pct' and not row[mode]['figma_passed'] else ''
                cells.append(f'<td{style}>{value:.2f}</td>')
        body.append(f'<tr><td>{name}<small>{node} · {escape(row["type"])}</small></td>'
                    + ''.join(cells)
                    + f'<td>{row["regression_px"]}</td></tr>')
    path.write_text("""<!doctype html><html lang="ru"><meta charset="utf-8">
<title>FitAI · Экран тренировки</title><style>
body{font:15px system-ui;margin:24px;color:#251e18}table{border-collapse:collapse;width:100%}
td,th{padding:6px 8px;border-bottom:1px solid #ddd;text-align:right}
td:first-child,th:first-child{text-align:left;max-width:520px}small{display:block;color:#675e54}
.review{background:#fff1cf;font-weight:bold}thead{position:sticky;top:0;background:#fff}td{font-variant-numeric:tabular-nums}input{min-width:280px}
</style><h1>Проверка экрана тренировки</h1>
<p>Каждая строка соответствует границам видимого слоя Figma в кадре 393 × 2415 при 1×.
Области родителей и потомков пересекаются. Системные панели воспроизведены тестовой сценой.</p>
<p>Основная ошибка — процент пикселей, где хотя бы один канал отличается больше чем на TOLERANCE из 255.
Значения выше 10% выделены. Дополнительно приведены строгая разница, доля пикселей с отклонением &gt; 16 и средняя ошибка RGB. В плоском режиме шесть стеклянных поверхностей используют цвет #18150F.
Последний столбец сравнивает плоский Flutter-кадр с зафиксированной версией Flutter попиксельно.</p>
<p><a href="workout_styled_comparison.png">Экран с градиентами</a> ·
<a href="workout_flat_comparison.png">Экран с плоской заливкой</a></p>
<label>Найти слой <input id="search" type="search" placeholder="Cat-cow, Field 1, 518:6280"></label>
<table><thead><tr><th rowspan="2">Путь и ID слоя</th><th colspan="4">С градиентом</th>
<th colspan="4">Плоский фон</th><th>Регрессия</th></tr><tr><th>Ошибка, %</th><th>Строго, %</th><th>&gt;16, %</th><th>MAE</th>
<th>Ошибка, %</th><th>Строго, %</th><th>&gt;16, %</th><th>MAE</th><th>Пиксели</th></tr></thead><tbody>""".replace("TOLERANCE", str(CHANNEL_TOLERANCE))
                    + '\n'.join(body) + """</tbody></table><script>
document.querySelector('input').oninput = event => {
 const query = event.target.value.toLowerCase();
 for (const row of document.querySelectorAll('tbody tr')) {
   row.hidden = !row.cells[0].textContent.toLowerCase().includes(query);
 }
};
</script></html>""", encoding='utf-8')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--directory', type=Path, default=DIRECTORY)
    args = parser.parse_args()
    manifest = json.loads(LAYERS.read_text())
    results = analyze(args.directory, manifest)
    report = {'channel_tolerance': CHANNEL_TOLERANCE, 'source': manifest['source'], 'frame': manifest['frame'], 'layers': results}
    (args.directory / 'workout_layers.json').write_text(json.dumps(report, ensure_ascii=False, indent=2))
    write_html(args.directory / 'workout_layers.html', results)
    screen = results[0]
    print(f'{len(results)} layers; styled {screen["styled"]["visual_error_pct"]}% vs Figma; '
          f'flat {screen["flat"]["visual_error_pct"]}% vs Figma; flat regression {screen["regression_px"]} px')
    if screen['regression_px']:
        parents = {r['parent'] for r in results}
        for row in results:
            if row['regression_px'] and row['id'] not in parents:
                print(f'{row["id"]} {" / ".join(row["path"][1:])}: {row["regression_px"]} changed px')
        return 1
    return 0 if all(screen[mode]['figma_passed'] for mode in ('styled', 'flat')) else 1


if __name__ == '__main__':
    raise SystemExit(main())
