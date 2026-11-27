import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:shimmer/shimmer.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitShimmer extends StatelessWidget {
  const UiKitShimmer({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Semantics(
      label: 'Загрузка',
      child: ExcludeSemantics(
        child: Shimmer.fromColors(
          baseColor: theme.colors.bgSecondary,
          highlightColor: Color.alphaBlend(theme.colors.bgControlStrong, theme.colors.bgSecondary),
          period: const Duration(milliseconds: 1400),
          enabled: !MediaQuery.disableAnimationsOf(context),
          child: child,
        ),
      ),
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitShimmerBlock extends StatelessWidget {
  const UiKitShimmerBlock({super.key, this.width, required this.height, this.radius = 8});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: UiKitTheme.of(context).colors.bgSecondary,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

@Preview(name: 'Shimmer')
Widget uiKitShimmerPreview() => const UiKitShimmer(
  child: Padding(
    padding: EdgeInsets.all(16),
    child: UiKitShimmerBlock(width: 180, height: 20),
  ),
);
