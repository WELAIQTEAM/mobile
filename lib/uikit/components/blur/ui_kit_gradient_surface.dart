import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

/// A blurred fill with an independently painted 1 px gradient stroke.
class UiKitGradientSurface extends StatelessWidget {
  const UiKitGradientSurface({super.key, required this.child, this.radius = 100, this.panel = false});
  final Widget child;
  final double radius;
  final bool panel;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: panel ? 14 : 12, sigmaY: panel ? 14 : 12),
      child: CustomPaint(
        painter: _SurfacePainter(radius, panel),
        child: Material(type: MaterialType.transparency, child: child),
      ),
    ),
  );
}

class _SurfacePainter extends CustomPainter {
  const _SurfacePainter(this.radius, this.panel);
  final double radius;
  final bool panel;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final outline = RRect.fromRectAndRadius(bounds, Radius.circular(radius)).scaleRadii();
    // Figma's linear gradient advances by 0.7 on each normalized axis.
    final normal = Offset(.7 / size.width, .7 / size.height);
    final end = normal / normal.distanceSquared;
    ui.Shader gradient(List<double> alphas, List<double> stops) =>
        ui.Gradient.linear(Offset.zero, end, [for (final a in alphas) Colors.white.withValues(alpha: a)], stops);
    canvas.drawRRect(outline, Paint()..shader = gradient([panel ? .14 : .13, .05, panel ? .09 : .08], [0, .5, 1]));
    canvas.drawDRRect(
      outline,
      outline.deflate(1),
      Paint()..shader = gradient([panel ? .5 : .45, .07, panel ? .25 : .22], [0, .45, 1]),
    );
    canvas.save();
    canvas.clipRRect(outline);
    final highlight = Path.combine(
      PathOperation.difference,
      Path()..addRRect(outline),
      Path()..addRRect(outline.shift(const Offset(0, 1))),
    );
    canvas.drawPath(
      highlight,
      Paint()
        ..color = Colors.white.withValues(alpha: panel ? .2 : .18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .5),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SurfacePainter old) => radius != old.radius || panel != old.panel;
}

@Preview(name: 'Gradient rim')
Widget gradientSurfacePreview() => const UiKitGradientSurface(child: SizedBox(width: 361, height: 52));
