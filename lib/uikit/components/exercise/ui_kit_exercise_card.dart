import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitExerciseCard extends StatelessWidget {
  const UiKitExerciseCard({super.key, required this.row});

  final UiKitOverviewExerciseRow row;

  @override
  Widget build(BuildContext context) => WorkoutExerciseSurface(
    child: Padding(padding: const EdgeInsets.all(1), child: row),
  );
}

class WorkoutExerciseSurface extends StatelessWidget {
  const WorkoutExerciseSurface({
    super.key,
    required this.child,
    this.radius = 20,
    this.borderColor = WorkoutColors.panelBorder,
  });
  final double radius;
  final Color borderColor;
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: WorkoutColors.panel,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor),
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

class UiKitOverviewExerciseRow extends StatelessWidget {
  const UiKitOverviewExerciseRow({
    super.key,
    required this.title,
    required this.subtitle,
    this.image,
    this.badge,
    this.onTap,
    this.onActions,
    this.useOverviewTypography = true,
    this.leading,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final ImageProvider? image;
  final String? badge;
  final bool useOverviewTypography;
  final Widget? leading, trailing;
  final VoidCallback? onTap;
  final VoidCallback? onActions;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final badgeLabel = badge;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            if (leading != null || badgeLabel != null) ...[
              leading ?? UiKitExerciseBadge(label: badgeLabel!, useOverviewTypography: useOverviewTypography),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: UiKitExerciseItem(
                title: title,
                subtitle: subtitle,
                image: image,
                imageSize: 56,
                imageRadius: 16,
                imageSpacing: 12,
                imageBackgroundColor: useOverviewTypography ? WorkoutColors.white.withValues(alpha: .06) : null,
                titleStyle: useOverviewTypography ? WorkoutText.featuredExerciseTitle : theme.text.workoutExerciseTitle,
                subtitleStyle: useOverviewTypography ? WorkoutText.caption : theme.text.caption,
                subtitleSpacing: 4,
                titleMaxLines: 1,
                trailing:
                    trailing ??
                    (onActions == null
                        ? null
                        : IconButton(
                            tooltip: 'Exercise actions',
                            onPressed: onActions,
                            constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
                            padding: EdgeInsets.zero,
                            alignment: Alignment.centerRight,
                            icon: Assets.uikit.iconExerciseMore.svg(
                              width: 20,
                              height: 20,
                              colorFilter: ColorFilter.mode(
                                useOverviewTypography ? WorkoutColors.muted : theme.textSecondary,
                                BlendMode.srcIn,
                              ),
                            ),
                          )),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UiKitExerciseBadge extends StatelessWidget {
  const UiKitExerciseBadge({super.key, required this.label, this.useOverviewTypography = false});
  final bool useOverviewTypography;
  final String label;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 32, minHeight: 24),
      decoration: BoxDecoration(
        color: (useOverviewTypography ? WorkoutColors.accent : theme.mutedGold).withValues(alpha: .16),
        border: Border.all(
          color: (useOverviewTypography ? WorkoutColors.accent : theme.mutedGold).withValues(alpha: .4),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(label, style: useOverviewTypography ? WorkoutText.sectionAction : theme.exerciseBadgeText),
        ),
      ),
    );
  }
}

@Preview(name: 'Overview exercise card')
Widget uiKitExerciseCardPreview() => SizedBox(
  width: 361,
  child: UiKitExerciseCard(
    row: UiKitOverviewExerciseRow(title: 'Squat hold', subtitle: '15 reps', badge: 'A1', onActions: () {}),
  ),
);
