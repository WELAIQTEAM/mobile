"""Write a diagnostic footer and JSON beside a local UIKit golden comparison."""
import argparse
import json
import os
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont, PngImagePlugin

ROOT = Path(__file__).resolve().parents[1]
FONT = ROOT / "assets/fonts/Onest.ttf"
GAP = 12
CHANNEL_TOLERANCE = 2
FIGMA_LIMIT_PCT = 10


def visual_error_pct(peak):
    """Share of pixels exceeding the measured rendering noise in at least one channel."""
    return round(100 * np.count_nonzero(peak > CHANNEL_TOLERANCE) / peak.size, 4)


def premultiplied(image):
    rgba = np.array(image.convert("RGBA"), dtype=np.uint16)
    rgba[:, :, :3] = (rgba[:, :, :3] * rgba[:, :, 3:] + 127) // 255
    return rgba.astype(np.int16)


def passes_figma_limit(peak):
    # Compare integer counts so rounding the displayed percentage cannot change the verdict.
    changed = int(np.count_nonzero(peak > CHANNEL_TOLERANCE))
    return 100 * changed <= FIGMA_LIMIT_PCT * peak.size


def edge_strength(rgb):
    # Largest neighbour contrast at either end of each horizontal/vertical edge.
    strength = np.zeros(rgb.shape[:2], dtype=np.int16)
    for axis in (0, 1):
        delta = np.abs(np.diff(rgb, axis=axis)).max(axis=2)
        for end in (0, 1):
            region = [slice(None), slice(None)]
            region[axis] = slice(1, None) if end else slice(None, -1)
            target = strength[tuple(region)]
            np.maximum(target, delta, out=target)
    return strength


def likely_shift(a, b):
    # Same interior for every candidate, so cropping cannot improve the score.
    radius = 4
    h, w = a.shape[:2]
    if min(h, w) < 20:
        return None
    ref = a[radius:h-radius, radius:w-radius]
    def error(dx, dy):
        moved = b[radius+dy:h-radius+dy, radius+dx:w-radius+dx]
        return float(np.abs(moved - ref).mean())
    original = error(0, 0)
    if original < 3:
        return None
    score, dx, dy = min((error(x, y), x, y) for x in range(-radius, radius+1)
                        for y in range(-radius, radius+1))
    gain = 1 - score / original
    if gain >= .40:
        return dict(flutter_offset_xy_px=[dx, dy], mae_reduction_pct=round(100 * gain, 1))


def diagnose(a, b, diff):
    rgb_a, rgb_b = a[:, :, :3], b[:, :, :3]
    edges = np.maximum(edge_strength(rgb_a), edge_strength(rgb_b))
    # Rank small regions by total absolute error, not count of tiny deviations.
    energy = diff.sum(axis=2)
    regions = []
    h, w = edges.shape
    for y in range(0, h, 32):
        for x in range(0, w, 96):
            tile = energy[y:y+32, x:x+96]
            regions.append((int(tile.sum()), x, y, tile.shape[1], tile.shape[0]))
    total_mass = int(energy.sum())
    findings = []
    for mass, x, y, width, height in sorted(regions, reverse=True)[:3]:
        if not mass:
            break
        region = np.s_[y:y+height, x:x+width]
        aa, bb = rgb_a[region], rgb_b[region]
        tile = energy[region]
        edge_share = float(tile[edges[region] >= 12].sum()) / mass
        evidence = dict(edge_error_share_pct=round(100 * edge_share, 1))
        shift = likely_shift(aa, bb) if edge_share >= .25 else None
        if shift:
            kind = "local_translation"
            evidence.update(shift)
        elif edge_share >= .5:
            # Numerous short high-contrast strokes on the same scanline are
            # compatible with glyphs, but also occur in icons or textures.
            strokes = edges[region] >= 24
            runs = (strokes[:, 1:] & ~strokes[:, :-1]).sum(axis=1)
            dense_rows = int(np.sum(runs >= 5))
            kind = "glyph_like_edges" if dense_rows >= 3 else "contour"
            evidence["dense_stroke_rows"] = dense_rows
        elif diff[region][:, :, 3].sum() > mass / 2:
            kind = "opacity"
        else:
            smooth = edges[region] < 12
            residual = (bb - aa)[smooth]
            if residual.size:
                p10, p90 = np.percentile(residual, [10, 90], axis=0)
                spread = round(float(max(p90 - p10)), 1)
                evidence["smooth_delta_spread_0_255"] = spread
                evidence["median_flutter_minus_figma_rgb"] = np.median(residual, axis=0).tolist()
                kind = "varying_fill" if spread >= 5 else "uniform_fill"
            else:
                kind = "unclassified"
        findings.append(dict(region_xywh=[x, y, width, height], signal=kind,
                             error_mass_pct=round(100 * mass / total_mass, 2), evidence=evidence))
    return findings


def analyze(reference, actual):
    report = dict(figma_size=list(reference.size), flutter_size=list(actual.size))
    if reference.size != actual.size:
        return dict(report, status="size_mismatch", figma_passed=False, mismatch_pct=None, visual_error_pct=None, findings=[])
    a, b = premultiplied(reference), premultiplied(actual)
    diff = np.abs(a - b)
    peak = diff.max(axis=2)
    changed = peak > 0
    count, total = int(changed.sum()), changed.size
    return dict(report, figma_passed=passes_figma_limit(peak), status="different" if count else "match", different_px=count, total_px=total,
                mismatch_pct=round(100 * count / total, 4), visual_error_pct=visual_error_pct(peak),
                rgb_mae_0_255=round(float(diff[:, :, :3].mean()), 3),
                rgba_delta_gt_16_pct=round(100 * float((peak > 16).mean()), 3),
                findings=diagnose(a, b, diff) if count else [])


def describe(f):
    x, y, w, h = f["region_xywh"]
    e = f["evidence"]
    labels = {
        "glyph_like_edges": "Штрихи букв/иконок",
        "contour": "Контуры",
        "opacity": "Альфа-канал",
        "varying_fill": "Неоднородная заливка (градиент/тень)",
        "uniform_fill": "Цвет заливки",
        "local_translation": "Вероятный сдвиг",
        "unclassified": "Причина не определена",
    }
    signal = f["signal"]
    if signal == "local_translation":
        dx, dy = e["flutter_offset_xy_px"]
        detail = f"смещение Flutter ({dx:+},{dy:+}) px, после совмещения MAE −{e['mae_reduction_pct']}%"
    elif signal.endswith("fill"):
        detail = f"медиана разности RGB {e['median_flutter_minus_figma_rgb']}, разброс {e['smooth_delta_spread_0_255']}"
    else:
        detail = f"на контурах {e['edge_error_share_pct']}% ошибки области"
    return f"({x},{y}) {w}×{h} · {labels[signal]} · {detail}"


def atomic_write(path, writer):
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        temp = Path(tmp.name)
    try:
        writer(temp)
        os.replace(temp, path)
    finally:
        temp.unlink(missing_ok=True)


def render(comparison):
    scenario = comparison.name.removesuffix("_comparison.png")
    sidecar = comparison.with_suffix(".json")
    archive = comparison.parent.name == "previous_comparisons"
    if archive:
        with Image.open(comparison) as old:
            height = int(old.info.get("pair_height", old.height))
            width = int(old.info.get("pair_width", old.width))
            pair = old.crop((0, 0, width, height)).convert("RGBA")
        half = (width - GAP) // 2
        if width != 2 * half + GAP or pair.crop((half, 0, half+GAP, height)).getextrema() != (
                (52, 52), (56, 56), (60, 60), (255, 255)):
            raise ValueError(f"Unknown historical image layout: {comparison}")
        ref = pair.crop((0, 0, half, height))
        actual = pair.crop((half+GAP, 0, width, height))
    else:
        def read(suffix):
            with Image.open(comparison.with_name(f"{scenario}_{suffix}.png")) as im:
                return im.convert("RGBA")
        ref, actual = read("figma"), read("flutter")
        pair = Image.new("RGBA", (ref.width+GAP+actual.width, max(ref.height, actual.height)), "#34383c")
        pair.alpha_composite(ref)
        pair.alpha_composite(actual, (ref.width+GAP, 0))
    report = dict(schema_version=3, channel_tolerance=CHANNEL_TOLERANCE, figma_limit_pct=FIGMA_LIMIT_PCT, scenario=scenario, owner=comparison.parent.parent.name if archive else comparison.parent.name,
                  source="archived_composite" if archive else "source_pair", **analyze(ref, actual))
    if report["status"] == "size_mismatch":
        summary = f"Размеры различаются · Figma {ref.size} · Flutter {actual.size}"
    else:
        summary = (f"Ошибка (Δ > {CHANNEL_TOLERANCE}): {report['visual_error_pct']:.2f}% · строго: {report['mismatch_pct']:.2f}%"
                   f" · MAE RGB {report['rgb_mae_0_255']}/255 · отклонение > 16: {report['rgba_delta_gt_16_pct']}%")
    width = max(pair.width, 640)
    font = ImageFont.truetype(str(FONT), 14)
    lines = []
    for raw in [f"{report['owner']} / {scenario}    Figma | Flutter", summary,
                *[describe(f) for f in report["findings"]]]:
        line = ""
        for word in raw.split():
            candidate = f"{line} {word}".strip()
            if line and font.getlength(candidate) > width - 24:
                lines.append(line)
                line = word
            else:
                line = candidate
        lines.append(line)
    canvas = Image.new("RGB", (width, pair.height+20+21*len(lines)), "#25282b")
    canvas.paste(pair, (0, 0))
    draw = ImageDraw.Draw(canvas)
    for i, line in enumerate(lines):
        draw.text((12, pair.height+8+i*21), line, fill="#f0f1f2", font=font)
    metadata = PngImagePlugin.PngInfo()
    metadata.add_text("pair_height", str(pair.height))
    metadata.add_text("pair_width", str(pair.width))
    atomic_write(comparison, lambda p: canvas.save(p, format="PNG", pnginfo=metadata))
    atomic_write(sidecar, lambda p: p.write_text(json.dumps(report, indent=2, ensure_ascii=False, allow_nan=False)+"\n", encoding="utf-8"))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("path", type=Path, help="Comparison PNG or a directory to refresh recursively")
    path = parser.parse_args().path
    for comparison in sorted(path.rglob("*_comparison.png")) if path.is_dir() else [path]:
        render(comparison)
