import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class WorkoutListRestBar extends StatelessWidget {
  const WorkoutListRestBar({
    super.key,
    required this.clock,
    this.nextRound,
    required this.onAddTime,
    required this.onSkip,
  });

  final Widget clock;
  final int? nextRound;
  final VoidCallback? onAddTime, onSkip;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final round = nextRound;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: UiKitGlassPanel.frosted(
          shadows: [theme.navigationShadow],
          innerShadow: theme.glassHighlight,
          blurSigma: 12,
          radius: 20,
          boundedBlur: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.only(left: 17, right: 17, top: 10, bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: theme.colors.bgAccentSubtle,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Assets.uikit.iconActiveRest.svg(
                      width: 20,
                      height: 20,
                      colorFilter: ColorFilter.mode(theme.colors.textAccent, BlendMode.srcIn),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(round == null ? 'Rest' : 'Rest · round $round next', style: theme.type.caption.secondary),
                        DefaultTextStyle.merge(style: theme.type.h3.accent, child: clock),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  UiKitButton(
                    label: '+15s',
                    minimumWidth: 59,
                    size: UiKitButtonSize.small,
                    width: UiKitButtonWidth.content,
                    variant: UiKitButtonVariant.glass,
                    boundedBlur: true,
                    onPressed: onAddTime,
                  ),
                  const SizedBox(width: 4),
                  UiKitButton(
                    label: 'Skip',
                    size: UiKitButtonSize.small,
                    width: UiKitButtonWidth.content,
                    glowRadius: 5,
                    onPressed: onSkip,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Rest between rounds')
Widget workoutListRestBarPreview() =>
    WorkoutListRestBar(clock: const Text('1:52'), nextRound: 2, onAddTime: () {}, onSkip: () {});
