"""Compare Android compositor captures with the home frame and its component crops."""
import argparse
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

REFERENCES = Path('test/uikit/figma')
OUTPUT = Path('build/uikit-goldens/figma')


def metadata(path):
    return json.loads(path.read_text())


def compare(reference, actual, directory, capture, mask_top=0, omit_indicator=False):
    if actual.size != reference.size:
        raise ValueError(f'Logical size mismatch: {actual.size} vs {reference.size}')
    expected = np.asarray(reference.convert('RGB')).astype(int)
    measured = np.asarray(actual.convert('RGB')).astype(int)
    delta = abs(expected - measured)
    mask = np.ones(delta.shape[:2], dtype=bool)
    mask[:mask_top] = False
    if omit_indicator:
        mask[-12:, 120:273] = False
    visible = delta[mask]
    report = dict(capture, logicalSize=list(reference.size), comparedPixels=int(mask.sum()),
                  strictMismatchPct=float(100 * (visible.max(axis=1) > 0).mean()),
                  deltaOver16Pct=float(100 * (visible.max(axis=1) > 16).mean()),
                  rgbMae=float(visible.mean()))
    directory.mkdir(parents=True, exist_ok=True)
    actual.save(directory / 'actual.png')
    diff = np.clip(delta * 4, 0, 255).astype('uint8')
    diff[~mask] = 0
    Image.fromarray(diff).save(directory / 'diff.png')
    pair = Image.new('RGB', (reference.width * 2, reference.height + 24))
    pair.paste(reference, (0, 24))
    pair.paste(actual, (reference.width, 24))
    labels = ImageDraw.Draw(pair)
    labels.text((3, 4), 'Figma', fill='white')
    labels.text((reference.width + 3, 4), 'Android', fill='white')
    pair.save(directory / 'comparison.png')
    (directory / 'report.json').write_text(json.dumps(report, indent=2) + '\n')
    print(f'{directory}: RGB MAE {report["rgbMae"]:.2f}, delta >16 {report["deltaOver16Pct"]:.2f}%')


def main(device, scenario):
    owner = Path(scenario)
    directory = OUTPUT / owner / 'android' / device
    frame = metadata((REFERENCES / owner).with_suffix('.json'))
    capture = metadata(directory / 'capture.json')
    source = Image.open((REFERENCES / owner).with_suffix('.png')).convert('RGB')
    if list(source.size) != frame['logicalSize']:
        raise ValueError('Unexpected Figma export dimensions')
    start, end = frame.get('excludedRows', (0, 0))
    reference = Image.new('RGB', (source.width, source.height - end + start))
    reference.paste(source.crop((0, 0, source.width, start)))
    reference.paste(source.crop((0, end, source.width, source.height)), (0, start))
    actual = Image.new('RGB', reference.size)
    covered = 0
    for index, offset in enumerate(capture['offsets']):
        sample = Image.open(directory / f'{owner.name}_{index}.png').convert('RGB')
        if sample.width != capture['physicalWidth']:
            raise ValueError('Unexpected device screenshot width')
        height = round(sample.height * source.width / sample.width)
        y = round(offset)
        if y > covered:
            raise ValueError('Missing screenshot rows')
        actual.paste(sample.resize((source.width, height), Image.Resampling.LANCZOS), (0, y))
        covered = max(covered, y + height)
    if covered < reference.height:
        raise ValueError('Incomplete device capture')
    capture['device'] = device
    compare(reference, actual, directory, capture, frame['systemChromeHeight'], True)
    for component in frame['components']:
        path = REFERENCES / component
        component_meta = metadata(path.with_suffix('.json'))
        x, y, w, h = component_meta.get('actualRect', component_meta['sourceRect'])
        if y >= end:
            y -= end - start
        crop = actual.crop((x, y, x + w, y + h))
        compare(Image.open(path.with_suffix('.png')), crop, OUTPUT / component / 'android' / device,
                capture, max(0, frame['systemChromeHeight'] - y))


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('device', help='device directory written by the integration test driver')
    parser.add_argument('--scenario', default='pages/HomePage/home')
    args = parser.parse_args()
    main(args.device, args.scenario)
