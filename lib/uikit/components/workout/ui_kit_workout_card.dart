import 'package:fitai/uikit/components/workout/ui_kit_workout_muscles.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitWorkoutCard extends StatelessWidget {
  const UiKitWorkoutCard({
    super.key,
    required this.day,
    this.muscles = const [],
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
  }) : _completed = true,
       muscles = const [];
  final bool _completed;

  final List<String> muscles;
  final String day;
  final String title;
  final String summary;
  final VoidCallback? onTap;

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
          spacing: 12,
          children: [
            if (_completed)
              DecoratedBox(
                decoration: BoxDecoration(color: theme.colors.bgAccent, shape: BoxShape.circle),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Assets.uikit.iconActiveCheck.svg(
                    width: 20,
                    height: 20,
                    excludeFromSemantics: true,
                    colorFilter: ColorFilter.mode(theme.colors.textOnAccent, BlendMode.srcIn),
                  ),
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _completed ? 4 : 8,
                children: [
                  if (_completed)
                    Text(day.toUpperCase(), style: theme.type.overline.accent)
                  else
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${day.toUpperCase()}${summary.isEmpty ? "" : " · "}',
                            style: theme.type.overline.accent,
                          ),
                          if (summary.isNotEmpty) TextSpan(text: summary, style: theme.type.caption.secondary),
                        ],
                      ),
                    ),
                  Text(
                    title.toUpperCase(),
                    style: _completed ? theme.type.h3.main : theme.type.h4.main,
                  ),
                  if (muscles.isNotEmpty) UiKitWorkoutMuscles(muscles: muscles),
                  if (_completed && summary.isNotEmpty) Text(summary, style: theme.type.caption.secondary),
                ],
              ),
            ),
            Assets.uikit.iconWorkoutChevron.svg(
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(
                theme.colors.textSecondary,
                BlendMode.srcIn,
              ),
            ),
          ],
        ),
      ),
    );
    return Material(
      color: theme.colors.bgSecondary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: _completed ? theme.colors.borderAccent : theme.colors.borderMain),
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
    day: 'Done · Tue, Dec 10',
    title: 'Legs & glutes',
    summary: '52 min · 4,320 kg · 2 personal bests',
    onTap: () {},
  ),
);
