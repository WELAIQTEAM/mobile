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
    this.blurSigma,
    this.handleSpacing = 20,
    this.bottomPadding = 33,
    this.confirmation = false,
  });
  static const _margin = EdgeInsets.only(left: 8, right: 8, bottom: 8);
  // Leave the rounded corners and antialiased edge inside the blurred area.
  static final confirmationOpaqueInsets =
      _margin + const EdgeInsets.symmetric(horizontal: 1, vertical: UiKitBottomSheetSurface._confirmationRadius + 1);

  final double handleSpacing;
  final double bottomPadding;
  final bool confirmation;
  final bool boundedBlur;
  final double? blurSigma;

  final Color? color;

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: _margin,
    child: UiKitBottomSheetSurface(
      color: color,
      confirmation: confirmation,
      boundedBlur: boundedBlur,
      blurSigma: blurSigma,
      child: SafeArea(
        top: false,
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 21,
            right: 21,
            bottom: math.max(bottomPadding, MediaQuery.paddingOf(context).bottom - 8),
          ),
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
  static const double _confirmationRadius = 20;

  const UiKitBottomSheetSurface({
    super.key,
    required this.child,
    this.color,
    this.boundedBlur = false,
    this.blurSigma,
    this.confirmation = false,
  });
  final bool confirmation;

  final Widget child;
  final Color? color;
  final bool boundedBlur;
  final double? blurSigma;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitGlassPanel.frosted(
      radius: confirmation ? _confirmationRadius : 36,
      fill: confirmation ? theme.confirmationSheetFill : null,
      rim: confirmation ? theme.confirmationSheetRim : null,
      boundedBlur: boundedBlur,
      blurSigma: blurSigma ?? (boundedBlur ? UiKitBoundedBlur.defaultSigma : 20),
      tint: color ?? theme.colors.bgSecondary,
      innerShadow: theme.glassHighlight,
      shadows: [theme.sheetShadow],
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
        color: UiKitTheme.of(context).colors.textDisabled,
        borderRadius: BorderRadius.circular(100),
      ),
    ),
  );
}

@Preview(name: 'Bottom sheet surface')
Widget uiKitBottomSheetSurfacePreview() =>
    const SizedBox(width: 393, child: UiKitBottomSheet(child: SizedBox(height: 100)));
