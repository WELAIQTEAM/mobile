import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class HomeFeaturedWorkoutCard extends StatelessWidget {
  const HomeFeaturedWorkoutCard({
    super.key,
    required this.tag,
    required this.title,
    required this.summary,
    required this.exercises,
    required this.actionLabel,
    required this.onPressed,
  });

  final String tag;
  final String title;
  final String summary;
  final List<({String name, String? detail})> exercises;
  final String actionLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: WorkoutColors.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
        side: const BorderSide(color: WorkoutColors.panelBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.all(21),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: WorkoutColors.badge,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  tag,
                  style: WorkoutText.featuredTag,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: WorkoutText.featuredTitle,
              ),
              const SizedBox(height: 8),
              Text(
                summary,
                style: WorkoutText.caption,
              ),
              if (exercises.isNotEmpty) ...[
                const SizedBox(height: 16),
                for (var index = 0; index < exercises.length; index++)
                  Container(
                    decoration: BoxDecoration(
                      border: index == 0 ? null : const Border(top: BorderSide(color: WorkoutColors.divider)),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: LayoutBuilder(
                      builder: (context, bounds) => Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text(
                              '${index + 1}'.padLeft(2, '0'),
                              style: WorkoutText.exerciseNumber,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              exercises[index].name,
                              style: WorkoutText.featuredExerciseTitle,
                            ),
                          ),
                          if (exercises[index].detail case final detail?) ...[
                            const SizedBox(width: 8),
                            ConstrainedBox(
                              constraints: BoxConstraints(maxWidth: bounds.maxWidth * .45),
                              child: Text(detail, style: WorkoutText.caption, textAlign: TextAlign.end),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 20),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                  boxShadow: [BoxShadow(color: WorkoutColors.buttonGlow, blurRadius: 12)],
                ),
                child: Material(
                  color: WorkoutColors.accent,
                  borderRadius: BorderRadius.circular(100),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onPressed,
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: Center(child: Text(actionLabel, style: WorkoutText.featuredAction)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Featured workout')
Widget homeFeaturedWorkoutPreview() => HomeFeaturedWorkoutCard(
  tag: 'TUE · RECOMMENDED',
  title: 'LEGS & GLUTES',
  summary: '50 min · 2 exercises',
  exercises: const [(name: 'Cat-cow', detail: 'Warm-up'), (name: 'Hip thrust', detail: '4 × 10')],
  actionLabel: 'REVIEW WORKOUT',
  onPressed: () {},
);
