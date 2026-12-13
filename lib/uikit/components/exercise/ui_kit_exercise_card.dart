import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_item.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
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
    this.borderColor,
  });
  final double radius;
  final Color? borderColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Material(
      color: theme.colors.bgSecondary,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: borderColor ?? theme.colors.borderMain),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class UiKitOverviewExerciseRow extends StatelessWidget {
  const UiKitOverviewExerciseRow({
    super.key,
    required this.title,
    required this.subtitle,
    this.image,
    this.badge,
    this.onOpen,
    this.onActions,
    this.actionsEnabled = true,
    this.useOverviewTypography = true,
    this.startPadding = 8,
    this.leading,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final ImageProvider? image;
  final String? badge;
  final bool useOverviewTypography;
  final double startPadding;
  final Widget? leading, trailing;
  final VoidCallback? onOpen, onActions;
  final bool actionsEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final badgeLabel = badge;
    final actions =
        trailing ??
        (onActions == null
            ? null
            : IconButton(
                tooltip: 'Exercise actions',
                onPressed: actionsEnabled ? onActions : null,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 44),
                padding: EdgeInsets.zero,
                alignment: Alignment.centerRight,
                icon: Assets.uikit.iconExerciseMore.svg(
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(
                    theme.colors.textSecondary,
                    BlendMode.srcIn,
                  ),
                ),
              ));
    final open = onOpen;
    final content = Padding(
      padding: EdgeInsets.only(left: startPadding, right: open == null ? 12 : 8, top: 8, bottom: 8),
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
              imageBackgroundColor: useOverviewTypography ? theme.colors.bgControl : null,
              titleStyle: theme.type.body.main,
              subtitleStyle: theme.type.caption.secondary,
              subtitleSpacing: 4,
              titleMaxLines: 1,
              trailing: open == null ? actions : null,
            ),
          ),
        ],
      ),
    );
    if (open == null) return content;
    return Row(
      children: [
        Expanded(
          child: InkWell(onTap: open, child: content),
        ),
        if (actions != null) Padding(padding: const EdgeInsets.only(right: 12), child: actions),
      ],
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
        color: theme.colors.bgAccentSubtle,
        border: Border.all(
          color: theme.colors.borderAccent,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(label, style: theme.type.caption.accent),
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
