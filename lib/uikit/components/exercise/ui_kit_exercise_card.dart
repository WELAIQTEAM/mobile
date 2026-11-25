import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitExerciseCard extends StatelessWidget {
  const UiKitExerciseCard({super.key, required this.row});

  final UiKitOverviewExerciseRow row;

  @override
  Widget build(BuildContext context) => UiKitGradientSurface(
    radius: 20,
    child: Padding(padding: const EdgeInsets.all(1), child: row),
  );
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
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
                titleStyle: useOverviewTypography ? theme.text.workoutSetValue : theme.text.workoutExerciseTitle,
                subtitleStyle: useOverviewTypography ? theme.text.stageCaption : theme.text.caption,
                subtitleSpacing: 4,
                titleMaxLines: 1,
                trailing: trailing ?? (onActions == null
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
                          colorFilter: ColorFilter.mode(theme.textSecondary, BlendMode.srcIn),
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

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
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
        color: theme.mutedGold.withValues(alpha: .16),
        border: Border.all(color: theme.mutedGold.withValues(alpha: .4)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(label, style: useOverviewTypography ? theme.text.overviewExerciseBadge : theme.exerciseBadgeText),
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
