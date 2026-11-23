import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/components/workout/ui_kit_set_row.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitActiveExerciseCard extends StatelessWidget {
  const UiKitActiveExerciseCard({
    super.key,
    required this.title,
    required this.log,
    this.noteLabel = 'Add a note',
    this.image,
    this.selected = false,
    this.insideGroup = false,
    this.onTap,
    this.onActions,
  });

  final String title;
  final String noteLabel;
  final Widget log;
  final ImageProvider? image;
  final bool selected;
  final bool insideGroup;
  final VoidCallback? onTap;
  final VoidCallback? onActions;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          child: UiKitExerciseItem(
            title: title,
            subtitle: noteLabel,
            subtitleLeading: Assets.uikit.iconActivePen.svg(width: 12, height: 12),
            image: image,
            imageSize: 48,
            imageRadius: 12,
            imageSpacing: 12,
            titleMaxLines: 1,
            titleStyle: theme.text.workoutExerciseTitle,
            subtitleStyle: theme.text.caption,
            subtitleSpacing: 4,
            trailing: SizedBox(
              width: 40,
              height: 48,
              child: IconButton(
                tooltip: 'Exercise actions',
                onPressed: onActions,
                padding: EdgeInsets.zero,
                alignment: Alignment.centerRight,
                icon: Assets.uikit.iconExerciseMore.svg(width: 20, height: 20),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        log,
      ],
    );
    if (insideGroup) return body;

    return UiKitGlassPanel.frosted(
      radius: 24,
      blurSigma: 12,
      gradientOpacity: .72,
      innerShadow: UiKitThemeData.glassInnerHighlight,
      borderColor: selected ? theme.accent.withValues(alpha: .6) : null,
      padding: const EdgeInsets.all(17),
      child: body,
    );
  }
}

@Preview(name: 'Active workout exercise')
Widget uiKitActiveExerciseCardPreview() => SizedBox(
  width: 361,
  child: UiKitActiveExerciseCard(
    title: 'Cat-cow',
    log: UiKitSetLog(
      listStyle: true,
      firstColumnLabel: 'SEC',
      rows: const [
        UiKitSetRow.completed(listStyle: true, number: 1, target: '45 sec × 5', firstValue: '45', secondValue: '5'),
      ],
      onAddSet: () {},
    ),
  ),
);
