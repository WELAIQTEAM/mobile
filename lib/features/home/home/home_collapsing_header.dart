import 'dart:math' as math;

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/chip/ui_kit_chip.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class HomeCollapsingHeader extends StatelessWidget {
  const HomeCollapsingHeader({super.key, required this.insets});

  final EdgeInsets insets;
  double get collapsedHeight => insets.top + kToolbarHeight;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, sliver) {
        final scale = sliver.crossAxisExtent / 393;
        final content = Padding(
          padding: EdgeInsets.only(
            top: math.max(275 * scale, insets.top),
            left: insets.left + 16,
            right: insets.right + 16,
            bottom: 2,
          ),
          child: const _ProgramDetails(),
        );
        return SliverResizingHeader(
          minExtentPrototype: SizedBox(height: collapsedHeight),
          maxExtentPrototype: content,
          child: LayoutBuilder(
            builder: (context, box) {
              if (box.maxHeight <= collapsedHeight) {
                return SizedBox(
                  height: collapsedHeight,
                  child: UiKitAppBar(
                    showBack: false,
                    onBack: null,
                    blur: true,
                    title: Text('FULL BODY STRENGTH', style: UiKitTheme.of(context).text.collapsedProgramTitle),
                  ),
                );
              }
              final background = UiKitTheme.of(context).background;
              return ClipRect(
                child: OverflowBox(
                  alignment: Alignment.bottomCenter,
                  minHeight: 0,
                  maxHeight: double.infinity,
                  child: Stack(
                    children: [
                      Positioned.fill(child: ColoredBox(color: background)),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: -3 * scale,
                        child: Assets.home.coach.image(
                          excludeFromSemantics: true,
                          fit: BoxFit.fitWidth,
                          filterQuality: FilterQuality.high,
                        ),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 393 * scale,
                        height: 169 * scale,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [background.withValues(alpha: 0), background, background],
                              stops: const [0, .5, 1],
                            ),
                          ),
                        ),
                      ),
                      content,
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _ProgramDetails extends StatelessWidget {
  const _ProgramDetails();

  @override
  Widget build(BuildContext context) {
    final text = UiKitTheme.of(context).text;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text('YOUR PROGRAM · WEEK 1 OF 12', style: text.programEyebrow),
        Text('FULL BODY\nSTRENGTH', style: text.programTitle),
        Text(
          'A structured program with exercises and a plan. Follow it weekly and we will tailor it to your progress.',
          style: text.programDescription,
        ),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            UiKitChip(label: '12 weeks', variant: UiKitChipVariant.outlined),
            UiKitChip(label: '3× per week', variant: UiKitChipVariant.outlined),
            UiKitChip(label: 'Gym', variant: UiKitChipVariant.outlined),
          ],
        ),
      ],
    );
  }
}

@Preview(name: 'Program header', size: Size(393, 562))
Widget programHeaderPreview() => const Material(
  child: CustomScrollView(slivers: [HomeCollapsingHeader(insets: EdgeInsets.zero)]),
);
