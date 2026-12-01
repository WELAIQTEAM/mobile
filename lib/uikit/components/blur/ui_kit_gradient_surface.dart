import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

/// A gradient fill with a narrow highlight and a 1 px gradient stroke.
@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitGradientSurface extends StatelessWidget {
  const UiKitGradientSurface({
    super.key,
    required this.child,
    this.radius = 100,
    this.panel = false,
    this.blur = true,
    this.boundedBlur = false,
    this.blurSigma,
    this.rimColor,
    this.solidRimColor,
  });
  final Widget child;
  final double radius;
  final bool panel;
  final bool blur;
  final bool boundedBlur;
  final double? blurSigma;
  final Color? rimColor, solidRimColor;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitGlassPanel.frosted(
      radius: radius,
      boundedBlur: boundedBlur,
      blurSigma: blur ? blurSigma ?? (panel ? 14 : 12) : 0,
      borderColor: solidRimColor,
      rim: rimColor == null ? theme.glassRim : theme.glassRimFor(rimColor!),
      innerShadow: theme.glassHighlight,
      child: child,
    );
  }
}

@Preview(name: 'Gradient rim')
Widget gradientSurfacePreview() => const UiKitGradientSurface(child: SizedBox(width: 361, height: 52));
