import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitWorkoutProgress extends StatelessWidget {
  const UiKitWorkoutProgress({
    super.key,
    required this.title,
    required this.elapsed,
    required this.completedSets,
    required this.totalSets,
    this.elapsedLabel = 'elapsed',
    this.setsLabel = 'sets done',
  });

  final String title;
  final String elapsed;
  final int completedSets;
  final int totalSets;
  final String elapsedLabel;
  final String setsLabel;

  @override
  Widget build(BuildContext context) {
    final text = UiKitTheme.of(context).text;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title.toUpperCase(), style: text.workoutProgressTitle),
        const SizedBox(height: 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.bottomLeft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(elapsed, style: text.workoutElapsed),
                    const SizedBox(width: 8),
                    Text(elapsedLabel, style: text.compactBody),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '$completedSets', style: text.workoutSetsDone),
                        TextSpan(text: ' / $totalSets', style: text.workoutSetsTotal),
                      ],
                    ),
                  ),
                  Text(setsLabel, style: text.caption),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

@Preview(name: 'Workout progress')
Widget uiKitWorkoutProgressPreview() => const SizedBox(
  width: 361,
  child: UiKitWorkoutProgress(title: 'Legs & glutes · Week 1', elapsed: '18:24', completedSets: 5, totalSets: 17),
);
