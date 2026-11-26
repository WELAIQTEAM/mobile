import 'package:fitai/uikit/components/blur/ui_kit_bounded_blur.dart';

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/button/workout_action_button.dart';
import 'package:fitai/uikit/components/progress/ui_kit_workout_progress.dart';
import 'package:fitai/uikit/theme/workout_design.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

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
                        Text(elapsed, style: WorkoutText.date),
                        const SizedBox(width: 6),
                        Text('· $done / $total sets', style: WorkoutText.videoCounter),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: 91,
                child: WorkoutActionButton(glowRadius: 18, label: 'Finish', height: 44, onPressed: onFinish),
              ),
              SizedBox(width: spacing),
              control(
                Assets.uikit.iconExerciseMore.svg(
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(WorkoutColors.white, BlendMode.srcIn),
                ),
                'Workout settings',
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
                        WorkoutSegmentState.highlighted => WorkoutColors.accent,
                        WorkoutSegmentState.partial => WorkoutColors.accent.withValues(alpha: .45),
                        WorkoutSegmentState.waiting => WorkoutColors.white.withValues(alpha: .18),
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

class WorkoutVideoTitle extends StatelessWidget {
  const WorkoutVideoTitle({super.key, required this.caption, required this.title, required this.chips});
  final String caption, title;
  final List<VideoExerciseChip> chips;
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (chips.isNotEmpty) ...[
              Assets.uikit.iconLoop.svg(
                width: 14,
                height: 14,
                colorFilter: ColorFilter.mode(WorkoutColors.accent, BlendMode.srcIn),
              ),
              const SizedBox(width: 6),
            ],
            Expanded(child: Text(caption.toUpperCase(), style: WorkoutText.workoutDay)),
          ],
        ),
        const SizedBox(height: 4),
        Text(title.toUpperCase(), maxLines: 2, overflow: TextOverflow.ellipsis, style: WorkoutText.featuredTitle),
        if (chips.isNotEmpty) ...[
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                for (final (index, item) in chips.indexed) ...[
                  if (index > 0) Icon(Icons.arrow_forward, size: 14, color: WorkoutColors.muted),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: (item.current ? WorkoutColors.accent : WorkoutColors.white).withValues(
                        alpha: item.current ? .18 : .06,
                      ),
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: (item.current ? WorkoutColors.accent : WorkoutColors.white).withValues(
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
                              color: item.current ? WorkoutColors.accent : WorkoutColors.white.withValues(alpha: .15),
                            ),
                            child: Text(
                              item.badge,
                              style: item.current ? WorkoutText.activeVideoBadge : WorkoutText.videoBadge,
                            ),
                          ),
                          Text(item.label, style: item.current ? WorkoutText.pillLabel : WorkoutText.inactiveChip),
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

class WorkoutVideoDock extends StatelessWidget {
  const WorkoutVideoDock({super.key, required this.summary, required this.logLabel, this.onLog, this.loading = false});
  final String summary, logLabel;
  final VoidCallback? onLog;
  final bool loading;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 17, right: 9, top: 8, bottom: 8),
      child: Row(
        spacing: 12,
        children: [
          Icon(Icons.keyboard_arrow_up, size: 18, color: WorkoutColors.white),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(summary, maxLines: 1, overflow: TextOverflow.ellipsis, style: WorkoutText.featuredExerciseTitle),
                Text('Tap to open log', style: WorkoutText.caption),
              ],
            ),
          ),
          SizedBox(
            width: 82,
            child: WorkoutActionButton(
              label: logLabel,
              onPressed: onLog,
              loading: loading,
              height: 48,
              glowRadius: 16,
              labelStyle: WorkoutText.videoLogAction,
            ),
          ),
        ],
      ),
    );
  }
}

class WorkoutVideoModeSelector extends StatelessWidget {
  const WorkoutVideoModeSelector({super.key, this.technique = false, this.onSelect});
  final bool technique;
  final ValueChanged<bool>? onSelect;
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: UiKitBoundedBlur(
        child: Material(
          shape: StadiumBorder(side: BorderSide(color: WorkoutColors.white.withValues(alpha: .1))),
          color: Colors.black.withValues(alpha: .4),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                for (final option in [false, true])
                  Material(
                    color: WorkoutColors.white.withValues(alpha: option == technique ? .16 : 0),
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
                                color: option ? WorkoutColors.destructive.withValues(alpha: .55) : WorkoutColors.accent,
                              ),
                            ),
                            Text(
                              option ? 'Technique' : 'Overview',
                              style: option == technique ? WorkoutText.videoBadge : WorkoutText.inactiveMode,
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
