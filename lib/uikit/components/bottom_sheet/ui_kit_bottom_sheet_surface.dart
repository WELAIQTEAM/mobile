import 'dart:math' as math;
import 'package:fitai/uikit/components/blur/ui_kit_bounded_blur.dart';

import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitBottomSheet extends StatelessWidget {
  const UiKitBottomSheet({
    super.key,
    required this.child,
    this.color,
    this.boundedBlur = false,
    this.handleSpacing = 20,
  });
  final double handleSpacing;
  final bool boundedBlur;

  final Color? color;

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
    child: UiKitBottomSheetSurface(
      color: color,
      boundedBlur: boundedBlur,
      child: SafeArea(
        top: false,
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(left: 21, right: 21, bottom: math.max(33, MediaQuery.paddingOf(context).bottom - 8)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              UiKitBottomSheetHandle(spacing: handleSpacing),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitBottomSheetSurface extends StatelessWidget {
  const UiKitBottomSheetSurface({super.key, required this.child, this.color, this.boundedBlur = false});

  final Widget child;
  final Color? color;
  final bool boundedBlur;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final white = theme.glassText;
    LinearGradient gradient(List<double> alphas, List<double> stops) => LinearGradient(
      colors: [for (final alpha in alphas) white.withValues(alpha: alpha)],
      stops: stops,
      transform: const UiKitSurfaceGradientTransform(),
    );
    return UiKitGlassPanel.frosted(
      radius: 36,
      boundedBlur: boundedBlur,
      blurSigma: boundedBlur ? UiKitBoundedBlur.defaultSigma : 20,
      tint: color ?? theme.controlSheetSurface,
      fill: gradient([.10, .03, .06], [0, .5, 1]),
      rim: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          for (final alpha in [.35, .1, .05]) white.withValues(alpha: alpha),
        ],
        stops: const [0, .5, 1],
      ),
      innerShadow: BoxShadow(color: white.withValues(alpha: .18), offset: const Offset(0, 1), blurRadius: .5),
      shadows: const [BoxShadow(color: Color(0x80000000), offset: Offset(0, -8), blurRadius: 40)],
      child: child,
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitBottomSheetHandle extends StatelessWidget {
  const UiKitBottomSheetHandle({super.key, this.spacing = 20});
  final double spacing;

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      margin: EdgeInsets.only(top: 9, bottom: spacing),
      width: 40,
      height: 5,
      decoration: BoxDecoration(
        color: UiKitTheme.of(context).glassText.withValues(alpha: .3),
        borderRadius: BorderRadius.circular(100),
      ),
    ),
  );
}

@Preview(name: 'Bottom sheet surface')
Widget uiKitBottomSheetSurfacePreview() =>
    const SizedBox(width: 393, child: UiKitBottomSheet(child: SizedBox(height: 100)));
