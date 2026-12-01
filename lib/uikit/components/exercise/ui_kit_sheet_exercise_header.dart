import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitSheetExerciseHeader extends StatelessWidget {
  const UiKitSheetExerciseHeader({
    super.key,
    required this.title,
    this.description = 'Choose an action for this exercise.',
    this.label,
    this.image,
    this.imageRadius = 16,
  });

  final String title;
  final String description;
  final String? label;
  final ImageProvider? image;
  final double imageRadius;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final caption = label;
    return UiKitExerciseItem(
      title: title.toUpperCase(),
      subtitle: description,
      image: image,
      imageSize: 64,
      imageBackgroundColor: theme.colors.bgControl,
      imageRadius: imageRadius,
      imageSpacing: 12,
      titleStyle: theme.type.h2.main,
      subtitleStyle: theme.type.caption.secondary,
      subtitleSpacing: 4,
      titlePrefix: caption == null
          ? null
          : Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(caption.toUpperCase(), style: theme.type.overline.accent),
            ),
    );
  }
}

@Preview(name: 'Exercise actions header')
Widget uiKitSheetExerciseHeaderPreview() => const SizedBox(
  width: 335,
  child: UiKitSheetExerciseHeader(title: 'Cable kickback', label: 'Superset 2 · 12 reps / leg'),
);
