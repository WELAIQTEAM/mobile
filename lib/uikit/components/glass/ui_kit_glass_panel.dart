import 'package:flutter/material.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

/// A refractive surface for the redesigned workout screens.
class UiKitGlassPanel extends StatelessWidget {
  const UiKitGlassPanel({
    super.key,
    required this.child,
    this.radius = 20,
    this.padding = EdgeInsets.zero,
    this.tint,
    this.borderColor,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final Color? tint;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) => GlassContainer(
    shape: LiquidRoundedSuperellipse(borderRadius: radius),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          border: borderColor == null ? null : Border.all(color: borderColor!),
        ),
        child: Material(
          color: tint ?? Colors.transparent,
          child: Padding(padding: padding, child: child),
        ),
      ),
    ),
  );
}
