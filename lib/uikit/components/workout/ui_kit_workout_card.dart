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
  });

  final String day;
  final String title;
  final String summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Material(
      color: theme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: theme.textPrimary.withValues(alpha: .05)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(left: 17, top: 13, right: 13, bottom: 13),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(day.toUpperCase(), style: theme.text.workoutDay),
                    const SizedBox(height: 2),
                    Text(title.toUpperCase(), style: theme.text.workoutRowTitle),
                    const SizedBox(height: 2),
                    Text(summary, style: theme.text.caption),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Assets.uikit.iconWorkoutChevron.svg(
                width: 20,
                height: 20,
                colorFilter: ColorFilter.mode(theme.textSecondary, BlendMode.srcIn),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Workout card')
Widget uiKitWorkoutCardPreview() => SizedBox(
  width: 361,
  child: UiKitWorkoutCard(day: 'Thu', title: 'Upper body push', summary: '45 min · 7 exercises', onTap: () {}),
);
