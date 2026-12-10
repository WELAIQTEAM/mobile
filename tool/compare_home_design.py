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


def compare(reference, actual, directory, capture, mask_top=0, omit_indicator=False, scale=1):
    if actual.size != reference.size:
        raise ValueError(f'Image size mismatch: {actual.size} vs {reference.size}')
    expected = np.asarray(reference.convert('RGB')).astype(int)
    measured = np.asarray(actual.convert('RGB')).astype(int)
    delta = abs(expected - measured)
    mask = np.ones(delta.shape[:2], dtype=bool)
    mask[:mask_top] = False
    if omit_indicator:
        mask[-round(12 * scale):, round(120 * scale):round(273 * scale)] = False
    visible = delta[mask]
    report = dict(capture, logicalSize=[round(n / scale) for n in reference.size], physicalSize=list(reference.size), exportScale=scale, comparedPixels=int(mask.sum()),
                  strictMismatchPct=float(100 * (visible.max(axis=1) > 0).mean()),
                  deltaOver2Pct=float(100 * (visible.max(axis=1) > 2).mean()),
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
    scale = frame['exportScale']
    def pixel(value):
        return round(value * scale)

    if (scale != 1 or frame.get('nativeComparison')) and source.width != capture['physicalWidth']:
        raise ValueError('Export the Figma frame at the native capture width')
    # Figma can round the fractional last scanline up. Crop it on the same
    # physical grid used to stitch the device capture.
    expected_height = pixel(frame['logicalSize'][1])
    if 'cardHeight' in capture and pixel(capture['cardHeight']) != expected_height:
        raise ValueError(f"Rendered card height {capture['cardHeight']} differs from Figma {frame['logicalSize'][1]}")
    if scale != 1 and source.height == expected_height + 1:
        source = source.crop((0, 0, source.width, expected_height))
    if list(source.size) != list(map(pixel, frame['logicalSize'])):
        raise ValueError('Unexpected Figma export dimensions')
    start, end = map(pixel, frame.get('excludedRows', (0, 0)))
    if 'sceneHeight' in capture and 'excludedRows' not in frame and pixel(capture['sceneHeight']) != expected_height:
        raise ValueError('Device scene and Figma frame have different cropped heights')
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
        y = pixel(offset)
        if y > covered:
            raise ValueError('Missing screenshot rows')
        if sample.width != source.width:
            sample = sample.resize((source.width, height), Image.Resampling.LANCZOS)
        actual.paste(sample, (0, y))
        covered = max(covered, y + height)
    if covered < reference.height:
        raise ValueError('Incomplete device capture')
    capture['device'] = device
    compare(reference, actual, directory, capture, pixel(frame['systemChromeHeight']), frame.get('systemIndicator', True), scale)
    if 'undoRect' in capture:
        component = Path('components/WorkoutReorder/split_undo')
        ref = Image.open((REFERENCES / component).with_suffix('.png')).convert('RGB')
        bounds = capture['undoRect']
        device_crop = Image.open(directory / 'undo.png').convert('RGB').crop(bounds)
        # Fractional export bounds can include a final partial pixel.
        width, height = map(pixel, metadata((REFERENCES / component).with_suffix('.json'))['logicalSize'])
        if any(value not in (expected, expected + 1) for image in (ref, device_crop)
               for value, expected in zip(image.size, (width, height))):
            raise ValueError('Unexpected Undo component dimensions')
        rect = (0, 0, width, height)
        compare(ref.crop(rect), device_crop.crop(rect), OUTPUT / component / 'android' / device, capture, scale=scale)
    for component in frame['components']:
        path = REFERENCES / component
        component_meta = metadata(path.with_suffix('.json'))
        x, y, w, h = component_meta.get('actualRect', component_meta['sourceRect'])
        x, y, right, bottom = map(pixel, (x, y, x + w, y + h))
        if y >= end:
            bottom -= end - start
            y -= end - start
        crop = actual.crop((x, y, right, bottom))
        compare(Image.open(path.with_suffix('.png')), crop, OUTPUT / component / 'android' / device,
                capture, max(0, pixel(frame['systemChromeHeight']) - y), scale=scale)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('device', help='device directory written by the integration test driver')
    parser.add_argument('--scenario', default='pages/HomePage/home')
    args = parser.parse_args()
    main(args.device, args.scenario)
