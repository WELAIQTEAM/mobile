import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

/// A blurred fill with an independently painted 1 px gradient stroke.
class UiKitGradientSurface extends StatelessWidget {
  const UiKitGradientSurface({
    super.key,
    required this.child,
    this.radius = 100,
    this.panel = false,
    this.rimColor,
    this.solidRimColor,
  });
  final Widget child;
  final double radius;
  final bool panel;
  final Color? rimColor, solidRimColor;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: panel ? 14 : 12, sigmaY: panel ? 14 : 12),
      // Composite the translucent fill, rim and controls together over the blurred backdrop.
      child: ClipRect(
        clipBehavior: Clip.antiAliasWithSaveLayer,
        child: CustomPaint(
          painter: _SurfacePainter(radius, panel, rimColor, solidRimColor),
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    ),
  );
}

class _SurfacePainter extends CustomPainter {
  const _SurfacePainter(this.radius, this.panel, this.rimColor, this.solidRimColor);
  final double radius;
  final bool panel;
  final Color? rimColor, solidRimColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final outline = RRect.fromRectAndRadius(bounds, Radius.circular(radius)).scaleRadii();
    // Figma's linear gradient advances by 0.7 on each normalized axis.
    final normal = Offset(.7 / size.width, .7 / size.height);
    final end = normal / normal.distanceSquared;
    ui.Shader gradient(List<double> alphas, List<double> stops, [Color color = Colors.white]) =>
        ui.Gradient.linear(Offset.zero, end, [for (final a in alphas) color.withValues(alpha: a)], stops);
    // The outer ClipRRect applies edge coverage to the composed surface once.
    canvas.drawRect(bounds, Paint()..shader = gradient([panel ? .14 : .13, .05, panel ? .09 : .08], [0, .5, 1]));
    // Blur the outside of the shifted outline into the fill (Figma inner shadow).
    final shadow = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(bounds.inflate(4))
      ..addRRect(outline.shift(const Offset(0, 1)));
    canvas.drawPath(
      shadow,
      Paint()
        ..color = Colors.white.withValues(alpha: panel ? .2 : .18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .75),
    );
    canvas.drawDRRect(
      RRect.fromRectAndRadius(bounds, Radius.zero),
      outline.deflate(1),
      solidRimColor != null
          ? (Paint()..color = solidRimColor!)
          : (Paint()
              ..shader = gradient([panel ? .5 : .45, .07, panel ? .25 : .22], [0, .45, 1], rimColor ?? Colors.white)),
    );
  }

  @override
  bool shouldRepaint(_SurfacePainter old) =>
      radius != old.radius || panel != old.panel || rimColor != old.rimColor || solidRimColor != old.solidRimColor;
}

@Preview(name: 'Gradient rim')
Widget gradientSurfacePreview() => const UiKitGradientSurface(child: SizedBox(width: 361, height: 52));
