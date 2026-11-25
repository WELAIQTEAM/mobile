import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitWorkoutCard extends StatelessWidget {
  const UiKitWorkoutCard({
    super.key,
    required this.day,
    required this.title,
    required this.summary,
    required this.onTap,
  }) : _completed = false;

  const UiKitWorkoutCard.completed({
    super.key,
    required this.day,
    required this.title,
    required this.summary,
    required this.onTap,
  }) : _completed = true;
  final bool _completed;

  final String day;
  final String title;
  final String summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final content = InkWell(
      onTap: onTap,
      child: Padding(
        padding: _completed
            ? const EdgeInsets.all(17)
            : const EdgeInsets.only(left: 17, top: 13, right: 13, bottom: 13),
        child: Row(
          children: [
            if (_completed) ...[
              DecoratedBox(
                decoration: BoxDecoration(color: theme.accent, shape: BoxShape.circle),
                child: SizedBox.square(
                  dimension: 44,
                  child: Center(child: Assets.uikit.iconActiveCheck.svg(width: 20, height: 20)),
                ),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(day.toUpperCase(), style: _completed ? theme.text.completedWorkoutDay : WorkoutText.workoutDay),
                  const SizedBox(height: 2),
                  Text(
                    title.toUpperCase(),
                    style: _completed ? theme.text.completedWorkoutTitle : WorkoutText.workoutRowTitle,
                  ),
                  if (summary.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(summary, style: _completed ? theme.text.caption : WorkoutText.caption),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Assets.uikit.iconWorkoutChevron.svg(
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(_completed ? theme.textSecondary : WorkoutColors.muted, BlendMode.srcIn),
            ),
          ],
        ),
      ),
    );
    if (_completed) {
      return UiKitGradientSurface(
        panel: true,
        radius: 20,
        solidRimColor: theme.accent.withValues(alpha: .45),
        child: content,
      );
    }
    return Material(
      color: WorkoutColors.panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: WorkoutColors.panelBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}

@Preview(name: 'Workout card')
Widget uiKitWorkoutCardPreview() => SizedBox(
  width: 361,
  child: UiKitWorkoutCard(day: 'Thu', title: 'Upper body push', summary: '45 min · 7 exercises', onTap: () {}),
);

@Preview(name: 'Completed workout')
Widget completedWorkoutCardPreview() => SizedBox(
  width: 361,
  child: UiKitWorkoutCard.completed(
    day: 'Done today',
    title: 'Legs & glutes',
    summary: '52 min · 4,320 kg · 2 personal bests',
    onTap: () {},
  ),
);
