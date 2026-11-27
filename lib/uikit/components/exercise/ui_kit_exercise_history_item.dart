import 'package:fitai/uikit/components/ui_kit_preview_background.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitExerciseHistoryItem extends StatelessWidget {
  const UiKitExerciseHistoryItem({
    super.key,
    required this.date,
    required this.workout,
    required this.sets,
    this.bestLabel,
  });

  final String date;
  final String workout;
  final List<String> sets;
  final String? bestLabel;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.colors.bgControlStrong, width: .4)),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Padding(
            padding: EdgeInsets.only(top: bestLabel == null ? 12 : 18, bottom: 12),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(date, style: theme.type.bodySmall.main),
                      const SizedBox(height: 2),
                      Text(workout, style: theme.type.caption.secondary),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 3,
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 14,
                    runSpacing: 4,
                    children: [for (final set in sets) Text(set, style: theme.type.bodySmall.main)],
                  ),
                ),
              ],
            ),
          ),
          if (bestLabel != null)
            Positioned(
              top: -6,
              right: 0,
              child: DecoratedBox(
                decoration: BoxDecoration(color: theme.colors.textAccent, borderRadius: BorderRadius.circular(100)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  child: Text(bestLabel!, style: theme.type.finePrint.onAccent),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

@Preview(name: 'Exercise history')
Widget uiKitExerciseHistoryItemPreview() => const UiKitPreviewBackground(
  child: SizedBox(
    width: 361,
    child: UiKitExerciseHistoryItem(
      date: 'November 6',
      workout: 'Legs & Glutes',
      sets: ['35kg x 8', '35kg x 8', '35kg x 8'],
      bestLabel: 'Personal Best',
    ),
  ),
);

@Preview(name: 'Exercise history without record')
Widget uiKitExerciseHistoryItemWithoutRecordPreview() => const UiKitPreviewBackground(
  child: SizedBox(
    width: 361,
    child: UiKitExerciseHistoryItem(
      date: 'November 4',
      workout: 'Legs & Glutes',
      sets: ['35kg x 8', '35kg x 8', '35kg x 8'],
    ),
  ),
);
