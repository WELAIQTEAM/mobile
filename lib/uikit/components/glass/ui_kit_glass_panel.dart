import 'dart:ui';
import 'package:fitai/uikit/components/blur/ui_kit_bounded_blur.dart';

import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// A refractive surface for the redesigned workout screens.
@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitGlassPanel extends StatelessWidget {
  const UiKitGlassPanel({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding = EdgeInsets.zero,
    this.tint,
    this.borderColor,
  }) : _frosted = false,
       _blurSigma = 0,
       boundedBlur = false,
       _gradientOpacity = 1,
       _innerShadow = null,
       _innerGlow = null,
       _fill = _surfaceGradient,
       _rim = _frostedRim,
       _shadows = const [];

  const UiKitGlassPanel.frosted({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding = EdgeInsets.zero,
    this.tint,
    this.borderColor,
    this._blurSigma = 14,
    this.boundedBlur = false,
    this._gradientOpacity = 1,
    this._shadows = const [],
    this._innerShadow,
    this._innerGlow,
    this._fill = _surfaceGradient,
    this._rim = _frostedRim,
  }) : _frosted = true;

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color? tint;
  final Color? borderColor;
  final bool _frosted;
  final bool boundedBlur;
  final double _blurSigma;
  final double _gradientOpacity;
  final BoxShadow? _innerShadow, _innerGlow;
  final Gradient _fill, _rim;
  final List<BoxShadow> _shadows;

  static const _surfaceGradient = LinearGradient(
    colors: [
      Color.from(alpha: .19, red: 1, green: 1, blue: 1),
      Color.from(alpha: .04, red: 1, green: 1, blue: 1),
      Color.from(alpha: .12, red: 1, green: 1, blue: 1),
    ],
    stops: [0, .5, 1],
    transform: UiKitSurfaceGradientTransform(),
  );

  static const _frostedRim = LinearGradient(
    colors: [
      Color.from(alpha: .5, red: 1, green: 1, blue: 1),
      Color.from(alpha: .07, red: 1, green: 1, blue: 1),
      Color.from(alpha: .25, red: 1, green: 1, blue: 1),
    ],
    stops: [0, .45, 1],
    transform: UiKitSurfaceGradientTransform(),
  );

  @override
  Widget build(BuildContext context) {
    final surface = Material(
      type: _frosted && tint == null ? MaterialType.transparency : MaterialType.canvas,
      color: tint ?? Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: _gradientOpacity == 1 ? _fill : _fill.scale(_gradientOpacity),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );

    if (_frosted) {
      final corners = BorderRadius.circular(radius);
      final panel = CustomPaint(
        foregroundPainter: UiKitSurfaceRimPainter(
          corners: corners,
          gradient: _rim,
          innerShadow: _innerShadow,
          innerGlow: _innerGlow,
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
                  filter: ImageFilter.blur(sigmaX: _blurSigma, sigmaY: _blurSigma),
                  child: panel,
                ),
        ),
      );
    }
    return GlassContainer(
      shape: LiquidRoundedSuperellipse(borderRadius: radius),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            border: borderColor == null ? null : Border.all(color: borderColor!),
          ),
          child: surface,
        ),
      ),
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitSurfaceRimPainter extends CustomPainter {
  const UiKitSurfaceRimPainter({required this.corners, this.gradient, this.color, this.innerShadow, this.innerGlow})
    : assert(gradient != null || color != null);

  final Gradient? gradient;
  final BorderRadius corners;
  final BoxShadow? innerShadow, innerGlow;
  final Color? color;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final outline = corners.toRRect(bounds);
    for (final shadow in [innerGlow, innerShadow].nonNulls) {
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
      innerGlow != oldDelegate.innerGlow ||
      color != oldDelegate.color;
}

@Preview(name: 'Frosted glass panel')
Widget uiKitFrostedGlassPanelPreview() => const ColoredBox(
  color: Color(0xFF060A0D),
  child: Padding(
    padding: EdgeInsets.all(16),
    child: UiKitGlassPanel.frosted(child: SizedBox(width: 240, height: 96)),
  ),
);

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitSurfaceGradientTransform extends GradientTransform {
  const UiKitSurfaceGradientTransform({this.xFactor = .7, this.yFactor = .7}) : assert(xFactor != 0 || yFactor != 0);

  final double xFactor, yFactor;

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    if (bounds.isEmpty) return null;

    // Figma's first gradient-transform row describes progress along both normalized axes.
    final normal = Offset(xFactor / bounds.width, yFactor / bounds.height);
    final axis = normal / (normal.distanceSquared * bounds.width);
    final origin = bounds.centerLeft;
    return Matrix4.identity()
      ..setEntry(0, 0, axis.dx)
      ..setEntry(0, 1, -axis.dy)
      ..setEntry(1, 0, axis.dy)
      ..setEntry(1, 1, axis.dx)
      ..setEntry(0, 3, bounds.left - axis.dx * origin.dx + axis.dy * origin.dy)
      ..setEntry(1, 3, bounds.top - axis.dy * origin.dx - axis.dx * origin.dy);
  }
}
