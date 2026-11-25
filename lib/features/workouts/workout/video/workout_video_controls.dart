import 'dart:ui';

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/progress/ui_kit_workout_progress.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class WorkoutVideoHeader extends StatelessWidget {
  const WorkoutVideoHeader({
    super.key,
    required this.elapsed,
    required this.done,
    required this.total,
    required this.segments,
    required this.onBack,
    this.spacing = 8,
    this.onFinish,
    this.onMore,
  });
  final double spacing;
  final String elapsed;
  final int done, total;
  final List<WorkoutSegmentState> segments;
  final VoidCallback onBack;
  final VoidCallback? onFinish, onMore;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    Widget control(Widget icon, String label, VoidCallback? tap) => SizedBox.square(
      dimension: 44,
      child: UiKitGradientSurface(
        child: IconButton(onPressed: tap, tooltip: label, icon: icon),
      ),
    );
    return Column(
      children: [
        MediaQuery.removePadding(
          context: context,
          removeTop: true,
          child: UiKitAppBar(
            toolbarHeight: 44,
            clipBehavior: Clip.none,
            showBack: false,
            onBack: onBack,
            title: Row(
              children: [
                control(Assets.uikit.iconActiveBack.svg(width: 20, height: 20), 'Back to exercises', onBack),
                SizedBox(width: spacing),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(elapsed, style: theme.text.workoutRowTitle),
                        const SizedBox(width: 6),
                        Text('· $done / $total sets', style: theme.text.videoCounter),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: 91,
                child: UiKitButton.glowing(label: 'Finish', height: 44, onPressed: onFinish),
              ),
              SizedBox(width: spacing),
              control(
                Assets.uikit.iconExerciseMore.svg(
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(theme.glassText, BlendMode.srcIn),
                ),
                'Exercise actions',
                onMore,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            spacing: 3,
            children: [
              for (final segment in segments)
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: switch (segment) {
                        WorkoutSegmentState.highlighted => theme.accent,
                        WorkoutSegmentState.partial => theme.accent.withValues(alpha: .45),
                        WorkoutSegmentState.waiting => theme.glassText.withValues(alpha: .18),
                      },
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

typedef VideoExerciseChip = ({String badge, String label, bool current});

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class WorkoutVideoTitle extends StatelessWidget {
  const WorkoutVideoTitle({super.key, required this.caption, required this.title, required this.chips});
  final String caption, title;
  final List<VideoExerciseChip> chips;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (chips.isNotEmpty) ...[
              Assets.uikit.iconLoop.svg(
                width: 14,
                height: 14,
                colorFilter: ColorFilter.mode(theme.accent, BlendMode.srcIn),
              ),
              const SizedBox(width: 6),
            ],
            Expanded(child: Text(caption.toUpperCase(), style: theme.text.videoEyebrow)),
          ],
        ),
        const SizedBox(height: 4),
        Text(title.toUpperCase(), maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.text.featuredTitle),
        if (chips.isNotEmpty) ...[
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                for (final (index, item) in chips.indexed) ...[
                  if (index > 0) Icon(Icons.arrow_forward, size: 14, color: theme.textSecondary),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: (item.current ? theme.accent : theme.glassText).withValues(
                        alpha: item.current ? .18 : .06,
                      ),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: (item.current ? theme.accent : theme.glassText).withValues(
                          alpha: item.current ? .5 : .12,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 5, right: 13, top: 5, bottom: 5),
                      child: Row(
                        spacing: 6,
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: item.current ? theme.accent : theme.glassText.withValues(alpha: .15),
                            ),
                            child: Text(
                              item.badge,
                              style: item.current ? theme.text.videoBadgeActive : theme.text.videoBadge,
                            ),
                          ),
                          Text(item.label, style: item.current ? theme.text.videoChipLabel : theme.text.videoInactiveChipLabel),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class WorkoutVideoDock extends StatelessWidget {
  const WorkoutVideoDock({super.key, required this.summary, required this.logLabel, this.onLog, this.loading = false});
  final String summary, logLabel;
  final VoidCallback? onLog;
  final bool loading;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 17, right: 9, top: 8, bottom: 8),
      child: Row(
        spacing: 12,
        children: [
          Icon(Icons.keyboard_arrow_up, size: 18, color: theme.glassText),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(summary, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.text.videoDockTitle),
                Text('Tap to open log', style: theme.text.s12.w400.secondary),
              ],
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 82),
            child: UiKitButton(
              label: logLabel,
              onPressed: onLog,
              loading: loading,
              height: 48,
              borderRadius: 100,
              glow: true,
              width: UiKitButtonWidth.content,
              labelStyle: theme.text.videoLogButton,
            ),
          ),
        ],
      ),
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class WorkoutVideoModeSelector extends StatelessWidget {
  const WorkoutVideoModeSelector({super.key, this.technique = false, this.onSelect});
  final bool technique;
  final ValueChanged<bool>? onSelect;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Material(
          shape: StadiumBorder(side: BorderSide(color: theme.glassText.withValues(alpha: .1))),
          color: Colors.black.withValues(alpha: .4),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                for (final option in [false, true])
                  Material(
                    color: theme.glassText.withValues(alpha: option == technique ? .16 : 0),
                    borderRadius: BorderRadius.circular(100),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: onSelect == null ? null : () => onSelect!(option),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                        child: Row(
                          spacing: 6,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: option ? theme.actionDestructive.withValues(alpha: .55) : theme.accent,
                              ),
                            ),
                            Text(
                              option ? 'Technique' : 'Overview',
                              style: option == technique ? theme.text.videoBadge : theme.text.videoInactiveMode,
                            ),
                          ],
                        ),
                      ),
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

@Preview(name: 'Video workout controls')
Widget videoWorkoutControlsPreview() => Material(
  child: Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      WorkoutVideoHeader(
        elapsed: '18:24',
        done: 5,
        total: 17,
        segments: WorkoutSegmentState.values,
        onBack: () {},
        onFinish: () {},
        onMore: () {},
      ),
      const WorkoutVideoTitle(
        caption: 'Superset 1 · Round 2 of 3',
        title: 'Romanian deadlift',
        chips: [
          (badge: 'A1', label: 'RDL 72 kg × 10', current: true),
          (badge: 'A2', label: 'Goblet 60 kg × 10', current: false),
        ],
      ),
      const WorkoutVideoModeSelector(),
      UiKitGradientSurface(
        child: WorkoutVideoDock(summary: 'Round 2 · 72 kg × 10', logLabel: 'Log A1', onLog: () {}),
      ),
    ],
  ),
);
