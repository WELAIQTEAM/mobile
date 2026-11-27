import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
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
            ? const EdgeInsets.symmetric(horizontal: 17, vertical: 19)
            : const EdgeInsets.only(left: 17, top: 13, right: 13, bottom: 13),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(day.toUpperCase(), style: _completed ? theme.type.overline.success : theme.type.overline.accent),
                  SizedBox(height: _completed ? 2 : 4),
                  Text(
                    title.toUpperCase(),
                    style: _completed ? theme.type.h3.main : theme.type.h4.main,
                  ),
                  if (summary.isNotEmpty) ...[
                    SizedBox(height: _completed ? 2 : 4),
                    Text(summary, style: theme.type.caption.secondary),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            (_completed ? Assets.uikit.iconActiveCheck : Assets.uikit.iconWorkoutChevron).svg(
              width: 20,
              height: 20,
              colorFilter: ColorFilter.mode(
                _completed ? theme.colors.textSuccess : theme.colors.textSecondary,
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
        side: BorderSide(color: theme.colors.borderMain),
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
