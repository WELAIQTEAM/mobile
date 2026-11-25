import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitSheetExerciseHeader extends StatelessWidget {
  const UiKitSheetExerciseHeader({
    super.key,
    required this.title,
    this.description = 'Choose an action for this exercise.',
    this.label,
    this.image,
  });

  final String title;
  final String description;
  final String? label;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final text = theme.text;
    final caption = label;
    return UiKitExerciseItem(
      title: title.toUpperCase(),
      subtitle: description,
      image: image,
      imageSize: 64,
      imageBackgroundColor: theme.glassText.withValues(alpha: .06),
      imageRadius: 16,
      imageSpacing: 12,
      titleStyle: text.sheetDisplay,
      subtitleStyle: text.caption,
      subtitleSpacing: 4,
      titlePrefix: caption == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(caption.toUpperCase(), style: text.workoutDay),
            ),
    );
  }
}

@Preview(name: 'Exercise actions header')
Widget uiKitSheetExerciseHeaderPreview() => const SizedBox(
  width: 335,
  child: UiKitSheetExerciseHeader(title: 'Cable kickback', label: 'Superset 2 · 12 reps / leg'),
);
