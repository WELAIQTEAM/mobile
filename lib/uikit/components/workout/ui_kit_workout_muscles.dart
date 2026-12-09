import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitWorkoutMuscles extends StatelessWidget {
  const UiKitWorkoutMuscles({super.key, required this.muscles});
  final List<String> muscles;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final name in muscles.take(2))
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: theme.colors.bgAccentSubtle,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Text(name, style: theme.type.caption.accent),
          ),
        if (muscles.length > 2)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Text('+ ${muscles.skip(2).take(2).join(', ')}', style: theme.type.caption.secondary),
          ),
      ],
    );
  }
}

@Preview(name: 'Workout muscles')
Widget workoutMusclesPreview() =>
    const UiKitWorkoutMuscles(muscles: ['Glutes', 'Hamstrings', 'Quads', 'Calves', 'Abs']);
