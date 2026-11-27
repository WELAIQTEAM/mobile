import 'dart:math' as math;

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/chip/ui_kit_chip.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class HomeProgramHeader extends StatelessWidget {
  const HomeProgramHeader({super.key, required this.insets, this.titleKey});

  final EdgeInsets insets;
  final Key? titleKey;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final scale = box.maxWidth / 393;
        final content = Padding(
          padding: EdgeInsets.only(
            top: math.max(289 * scale, insets.top),
            left: insets.left + 16,
            right: insets.right + 16,
            bottom: 2,
          ),
          child: _ProgramDetails(titleKey: titleKey),
        );
        final background = UiKitTheme.of(context).colors.bgMain;
        return Stack(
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
        );
      },
    );
  }
}

class _ProgramDetails extends StatelessWidget {
  const _ProgramDetails({this.titleKey});
  final Key? titleKey;

  @override
  Widget build(BuildContext context) {
    final type = UiKitTheme.of(context).type;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Text('YOUR PROGRAM · WEEK 1 OF 12', style: type.overline.accent),
        Text('FULL BODY\nSTRENGTH', key: titleKey, style: type.programHero.main),
        Text(
          'A structured program with exercises and a plan. Follow it weekly and we will tailor it to your progress.',
          style: type.body.main,
        ),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            UiKitChip(label: '12 weeks'),
            UiKitChip(label: '3 × per week'),
            UiKitChip(label: 'Gym'),
          ],
        ),
      ],
    );
  }
}

@Preview(name: 'Program header', size: Size(393, 562))
Widget programHeaderPreview() => const Material(
  child: Align(
    alignment: Alignment.topCenter,
    child: HomeProgramHeader(insets: EdgeInsets.zero),
  ),
);
