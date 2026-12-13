import 'package:fitai/uikit/components/blur/ui_kit_bounded_blur.dart';

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/progress/ui_kit_workout_progress.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

Widget videoHeaderControl(Widget icon, String label, VoidCallback? tap) => SizedBox.square(
  dimension: 44,
  child: UiKitGradientSurface(
    child: IconButton(onPressed: tap, tooltip: label, icon: icon),
  ),
);

class WorkoutVideoHeader extends StatelessWidget {
  const WorkoutVideoHeader({
    super.key,
    required this.elapsed,
    required this.done,
    required this.total,
    required this.segments,
    required this.onBack,
    this.spacing = 8,
    this.currentIndex,
    this.onFinish,
    this.onMore,
  });
  final double spacing;
  final int? currentIndex;
  final Widget elapsed;
  final int done, total;
  final List<WorkoutSegmentState> segments;
  final VoidCallback onBack;
  final VoidCallback? onFinish, onMore;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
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
                videoHeaderControl(Assets.uikit.iconActiveBack.svg(width: 20, height: 20), 'Back to exercises', onBack),
                SizedBox(width: spacing),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        DefaultTextStyle.merge(style: theme.type.h3.main, child: elapsed),
                        const SizedBox(width: 4),
                        Text('· $done / $total sets', style: theme.type.caption.main),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              UiKitButton(
                label: 'Finish',
                size: UiKitButtonSize.compact,
                width: UiKitButtonWidth.content,
                minimumWidth: 0,
                onPressed: onFinish,
              ),
              SizedBox(width: spacing),
              videoHeaderControl(
                Assets.uikit.iconExerciseMore.svg(
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(theme.colors.textMain, BlendMode.srcIn),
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
            spacing: 4,
            children: [
              for (final (index, segment) in segments.indexed)
                Expanded(
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      boxShadow: index == currentIndex ? [theme.compactAccentGlow] : null,
                      color: index == currentIndex
                          ? theme.colors.bgAccentSubtle
                          : switch (segment) {
                              WorkoutSegmentState.highlighted => theme.colors.bgAccent,
                              WorkoutSegmentState.partial => theme.colors.bgAccentSubtle,
                              WorkoutSegmentState.waiting => theme.colors.bgControlStrong,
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
                colorFilter: ColorFilter.mode(theme.colors.bgAccent, BlendMode.srcIn),
              ),
              const SizedBox(width: 4),
            ],
            Expanded(child: Text(caption.toUpperCase(), style: theme.type.overline.accent)),
          ],
        ),
        const SizedBox(height: 4),
        Text(title.toUpperCase(), maxLines: 2, overflow: TextOverflow.ellipsis, style: theme.type.h1.main),
        if (chips.isNotEmpty) ...[
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                for (final (index, item) in chips.indexed) ...[
                  if (index > 0)
                    Assets.uikit.iconVideoNext.svg(
                      width: 14,
                      height: 14,
                      colorFilter: ColorFilter.mode(theme.colors.textSecondary, BlendMode.srcIn),
                    ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: item.current ? theme.colors.bgAccentSubtle : theme.colors.bgControl,
                      borderRadius: BorderRadius.circular(100),
                      border: Border.all(
                        color: item.current ? theme.colors.borderAccent : theme.colors.borderMain,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(left: 5, right: 13, top: 5, bottom: 5),
                      child: Row(
                        spacing: 4,
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: item.current ? theme.colors.bgAccent : theme.colors.bgControlStrong,
                            ),
                            child: Text(
                              item.badge,
                              style: item.current ? theme.type.caption.onAccent : theme.type.caption.main,
                            ),
                          ),
                          Text(item.label, style: theme.type.caption.main),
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
    final theme = UiKitTheme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 17, right: 9, top: 10, bottom: 10),
      child: Row(
        spacing: 12,
        children: [
          Assets.uikit.iconOpenLog.svg(
            width: 18,
            height: 18,
            colorFilter: ColorFilter.mode(theme.colors.textMain, BlendMode.srcIn),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(summary, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.type.body.main),
                Text(
                  'Tap to open log',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.type.caption.secondary,
                ),
              ],
            ),
          ),
          UiKitButton(
            label: logLabel,
            size: UiKitButtonSize.compact,
            width: UiKitButtonWidth.content,
            minimumWidth: 0,
            onPressed: onLog,
            loading: loading,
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
    final theme = UiKitTheme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: UiKitBoundedBlur(
        child: Material(
          shape: StadiumBorder(side: BorderSide(color: theme.colors.borderMain)),
          color: theme.colors.bgOverlay,
          child: Padding(
            padding: const EdgeInsets.all(5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                for (final option in [false, true])
                  Semantics(
                    selected: option == technique,
                    button: true,
                    child: Material(
                      color: option == technique ? theme.colors.bgControlStrong : theme.transparent,
                      borderRadius: BorderRadius.circular(100),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: onSelect == null ? null : () => onSelect!(option),
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8, right: 12, top: 4, bottom: 4),
                          child: Row(
                            spacing: 4,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: option ? theme.colors.textError : theme.colors.bgAccent,
                                ),
                              ),
                              Text(
                                option ? 'Technique' : 'Overview',
                                style: theme.type.caption.main,
                              ),
                            ],
                          ),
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
        elapsed: const Text('18:24'),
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
        boundedBlur: true,
        child: WorkoutVideoDock(summary: 'Round 2 · 72 kg × 10', logLabel: 'Log A1', onLog: () {}),
      ),
    ],
  ),
);
