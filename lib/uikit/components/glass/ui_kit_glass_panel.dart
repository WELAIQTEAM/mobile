import 'dart:ui';

import 'package:fitai/uikit/components/blur/ui_kit_bounded_blur.dart';
import 'package:fitai/uikit/components/ui_kit_preview_background.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

/// Frosted glass with a gradient rim and optional backdrop blur.
class UiKitGlassPanel extends StatelessWidget {
  const UiKitGlassPanel.frosted({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding = EdgeInsets.zero,
    this.tint,
    this.borderColor,
    this._blurSigma = 14,
    this.boundedBlur = false,
    this._shadows = const [],
    this._innerShadow,
    this._fill,
    this._rim,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color? tint;
  final Color? borderColor;
  final bool boundedBlur;
  final double _blurSigma;
  final BoxShadow? _innerShadow;
  final Gradient? _fill, _rim;
  final List<BoxShadow> _shadows;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final fill = _fill ?? theme.glassFill;
    final surface = Material(
      type: tint == null ? MaterialType.transparency : MaterialType.canvas,
      color: tint ?? theme.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: fill,
        ),
        child: Padding(padding: padding, child: child),
      ),
    );

    final corners = BorderRadius.circular(radius);
    final panel = CustomPaint(
      foregroundPainter: UiKitSurfaceRimPainter(
        corners: corners,
        gradient: _rim ?? theme.glassRim,
        innerShadow: _innerShadow,
        color: borderColor,
      ),
      child: surface,
    );
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: corners, boxShadow: _shadows),
      child: ClipRRect(
        borderRadius: corners,
        child: boundedBlur
            ? UiKitBoundedBlur(sigma: _blurSigma, child: panel)
            : BackdropFilter(
                enabled: _blurSigma > 0,
                filter: ImageFilter.blur(sigmaX: _blurSigma, sigmaY: _blurSigma),
                child: panel,
              ),
      ),
    );
  }
}

class UiKitSurfaceRimPainter extends CustomPainter {
  const UiKitSurfaceRimPainter({required this.corners, this.gradient, this.color, this.innerShadow})
    : assert(gradient != null || color != null);

  final Gradient? gradient;
  final BorderRadius corners;
  final BoxShadow? innerShadow;
  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final outline = corners.toRRect(bounds);
    if (innerShadow case final shadow?) {
      final extent = 3 * shadow.blurSigma + shadow.offset.distance;
      canvas.save();
      canvas.clipRRect(outline);
      canvas.drawDRRect(
        RRect.fromRectAndRadius(bounds.inflate(extent), Radius.zero),
        outline.shift(shadow.offset),
        shadow.toPaint(),
      );
      canvas.restore();
    }
    final border = color;
    final paint = border == null ? (Paint()..shader = gradient!.createShader(bounds)) : (Paint()..color = border);
    canvas.drawDRRect(outline, outline.deflate(1), paint);
  }

  @override
  bool shouldRepaint(UiKitSurfaceRimPainter oldDelegate) =>
      gradient != oldDelegate.gradient ||
      corners != oldDelegate.corners ||
      innerShadow != oldDelegate.innerShadow ||
      color != oldDelegate.color;
}

@Preview(name: 'Frosted glass panel')
Widget uiKitFrostedGlassPanelPreview() => const UiKitPreviewBackground(
  child: Padding(
    padding: EdgeInsets.all(16),
    child: UiKitGlassPanel.frosted(child: SizedBox(width: 240, height: 96)),
  ),
);
