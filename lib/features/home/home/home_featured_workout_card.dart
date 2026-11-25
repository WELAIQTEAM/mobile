import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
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
    final theme = UiKitTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: theme.sheetBarrier, offset: const Offset(0, 14), blurRadius: 32)],
      ),
      child: UiKitGradientSurface(
        panel: true,
        radius: 28,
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
                    color: theme.accent.withValues(alpha: .16),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    tag,
                    style: theme.text.featuredTag,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: theme.text.featuredTitle,
                ),
                const SizedBox(height: 8),
                Text(
                  summary,
                  style: theme.text.caption,
                ),
                if (exercises.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  for (var index = 0; index < exercises.length; index++)
                    Container(
                      decoration: BoxDecoration(
                        border: index == 0 ? null : const Border(top: BorderSide(color: Color(0x14FFFFFF))),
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
                                style: theme.text.exerciseNumber,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                exercises[index].name,
                                style: theme.text.featuredExerciseTitle,
                              ),
                            ),
                            if (exercises[index].detail case final detail?) ...[
                              const SizedBox(width: 8),
                              ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: bounds.maxWidth * .45),
                                child: Text(detail, style: theme.text.caption, textAlign: TextAlign.end),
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
                    boxShadow: [BoxShadow(color: theme.accent.withValues(alpha: .45), blurRadius: 16)],
                  ),
                  child: UiKitButton(
                    label: actionLabel,
                    onPressed: onPressed,
                    height: 52,
                    borderRadius: 100,
                    labelStyle: theme.text.featuredAction,
                  ),
                ),
              ],
            ),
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
