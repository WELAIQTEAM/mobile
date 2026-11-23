import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitExerciseCard extends StatelessWidget {
  const UiKitExerciseCard({super.key, required this.row});

  final UiKitOverviewExerciseRow row;

  @override
  Widget build(BuildContext context) => UiKitGlassPanel.frosted(
    blurSigma: 12,
    gradientOpacity: .72,
    innerShadow: UiKitThemeData.glassInnerHighlight,
    child: Padding(padding: const EdgeInsets.all(1), child: row),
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
  });

  final String title;
  final String subtitle;
  final ImageProvider? image;
  final String? badge;
  final VoidCallback? onTap;
  final VoidCallback? onActions;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final badgeLabel = badge;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            if (badgeLabel != null) ...[
              Container(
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
                    child: Text(badgeLabel, style: theme.exerciseBadgeText),
                  ),
                ),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: UiKitExerciseItem(
                title: title,
                subtitle: subtitle,
                image: image,
                imageSize: 56,
                imageRadius: 14,
                imageSpacing: 14,
                titleStyle: theme.text.compactTitle,
                subtitleStyle: theme.text.compactBody,
                subtitleSpacing: 3,
                titleMaxLines: 1,
                trailing: onActions == null
                    ? null
                    : IconButton(
                        tooltip: 'Exercise actions',
                        onPressed: onActions,
                        constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
                        padding: EdgeInsets.zero,
                        alignment: Alignment.centerRight,
                        icon: Assets.uikit.iconExerciseMore.svg(width: 20, height: 20),
                      ),
              ),
            ),
          ],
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
