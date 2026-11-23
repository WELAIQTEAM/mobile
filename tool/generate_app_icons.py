#!/usr/bin/env python3
"""Generate mobile and Wear OS launcher icons from the checked-in icon kit.

Requires Pillow. Run from any directory with: python3 tool/generate_app_icons.py
"""

import json
from pathlib import Path
import shutil

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / 'assets' / 'icon'
IOS_OUTPUT = ROOT / 'ios' / 'Runner' / 'Assets.xcassets' / 'AppIcon.appiconset'
DENSITIES = {
    'mdpi': (48, 108),
    'hdpi': (72, 162),
    'xhdpi': (96, 216),
    'xxhdpi': (144, 324),
    'xxxhdpi': (192, 432),
}


def resized(image, size):
    return image.resize((size, size), Image.Resampling.LANCZOS)


def generate_ios():
    source = Image.open(SOURCE / 'ios' / 'app-icon-1024.png').convert('RGB')
    contents_path = IOS_OUTPUT / 'Contents.json'
    contents = json.loads(contents_path.read_text())
    for entry in contents['images']:
        if entry.get('idiom') == 'universal':
            continue
        filename = entry.get('filename')
        if filename:
            size = round(float(entry['size'].split('x')[0]) * int(entry['scale'][0]))
            resized(source, size).save(IOS_OUTPUT / filename, optimize=True)

    contents['images'] = [entry for entry in contents['images'] if entry.get('idiom') != 'universal']
    for appearance, source_name, output_name in (
        (None, 'app-icon-1024.png', 'AppIcon-Any-1024.png'),
        ('dark', 'app-icon-1024-dark-transparent.png', 'AppIcon-Dark-1024.png'),
        ('tinted', 'app-icon-1024-tinted-grayscale.png', 'AppIcon-Tinted-1024.png'),
    ):
        shutil.copyfile(SOURCE / 'ios' / source_name, IOS_OUTPUT / output_name)
        entry = {'filename': output_name, 'idiom': 'universal', 'platform': 'ios', 'size': '1024x1024'}
        if appearance:
            entry['appearances'] = [{'appearance': 'luminosity', 'value': appearance}]
        contents['images'].append(entry)
    contents_path.write_text(json.dumps(contents, indent=2, ensure_ascii=False) + '\n')


def round_icon(image, size):
    # Draw the mask at high resolution for smooth edges on older launchers.
    mask_size = size * 4
    mask = Image.new('L', (mask_size, mask_size), 0)
    ImageDraw.Draw(mask).ellipse((0, 0, mask_size - 1, mask_size - 1), fill=255)
    result = resized(image, size).convert('RGBA')
    result.putalpha(mask.resize((size, size), Image.Resampling.LANCZOS))
    return result


def generate_android(module):
    res = ROOT / 'android' / module / 'src' / 'main' / 'res'
    legacy = Image.open(SOURCE / 'ios' / 'app-icon-1024.png').convert('RGB')
    foreground = Image.open(SOURCE / 'android' / 'adaptive-foreground-1024.png').convert('RGBA')
    monochrome = Image.open(SOURCE / 'android' / 'adaptive-monochrome-1024.png').convert('RGBA')
    for density, (icon_size, layer_size) in DENSITIES.items():
        directory = res / f'mipmap-{density}'
        directory.mkdir(parents=True, exist_ok=True)
        if module == 'app':
            resized(legacy, icon_size).save(directory / 'ic_launcher.webp', format='WEBP', lossless=True)
            round_icon(legacy, icon_size).save(directory / 'ic_launcher_round.webp', format='WEBP', lossless=True)
        else:
            resized(legacy, icon_size).save(directory / 'ic_launcher.png', optimize=True)
            round_icon(legacy, icon_size).save(directory / 'ic_launcher_round.png', optimize=True)
        resized(foreground, layer_size).save(directory / 'ic_launcher_foreground.png', optimize=True)
        resized(monochrome, layer_size).save(directory / 'ic_launcher_monochrome.png', optimize=True)

    adaptive_dir = res / 'mipmap-anydpi-v26'
    adaptive_dir.mkdir(parents=True, exist_ok=True)
    adaptive = '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
'''
    for name in ('ic_launcher.xml', 'ic_launcher_round.xml'):
        (adaptive_dir / name).write_text(adaptive)
    values = res / 'values'
    values.mkdir(parents=True, exist_ok=True)
    (values / 'ic_launcher_background.xml').write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        '    <color name="ic_launcher_background">#0B0B0D</color>\n</resources>\n'
    )
    if module == 'app':
        resized(legacy, 512).save(ROOT / 'android' / 'app' / 'src' / 'main' / 'ic_launcher-playstore.png', optimize=True)


def main():
    generate_ios()
    generate_android('app')
    generate_android('wear')


if __name__ == '__main__':
    main()
