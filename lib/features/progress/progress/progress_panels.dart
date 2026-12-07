import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/statistics/ui_kit_metric_strip.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/progress/progress_statistics.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/features/progress/progress/progress_panel.dart';
import 'package:fitai/uikit/components/tabs/ui_kit_tabs.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

extension ProgressPeriodLabel on ProgressPeriod {
  String get label => switch (this) {
    ProgressPeriod.week => 'Week',
    ProgressPeriod.month => 'Month',
    ProgressPeriod.threeMonths => '3 months',
    ProgressPeriod.allTime => 'All time',
  };
  String get interval => switch (this) {
    ProgressPeriod.week => 'This week',
    ProgressPeriod.month => 'This month',
    ProgressPeriod.threeMonths => 'Last 3 months',
    ProgressPeriod.allTime => 'All time',
  };
}

class ProgressPeriodTabs extends StatelessWidget {
  const ProgressPeriodTabs({super.key, required this.period, required this.onSelect});
  final ProgressPeriod period;
  final ValueChanged<ProgressPeriod> onSelect;
  @override
  Widget build(BuildContext context) => UiKitTabs<ProgressPeriod>(
    items: {for (final p in ProgressPeriod.values) p: p.label},
    selected: period,
    onSelected: onSelect,
  );
}

class ProgressMetrics extends StatelessWidget {
  const ProgressMetrics({super.key, required this.stats});
  final ProgressStatistics stats;
  @override
  Widget build(BuildContext context) {
    return ProgressMetricStrip(
      items: [
        ('${stats.workouts}', 'Workouts'),
        ('${stats.sets}', 'Sets'),
        ('${stats.records}', 'PRs'),
        ('${stats.streak} WK', 'Streak'),
      ],
    );
  }
}

typedef ProgressMetricStrip = UiKitMetricStrip;

class ProgressRecordCard extends StatelessWidget {
  const ProgressRecordCard({
    super.key,
    required this.record,
    required this.count,
    required this.period,
    required this.onTap,
  });
  final ProgressRecord record;
  final int count;
  final ProgressPeriod period;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return UiKitGradientSurface(
      radius: 20,
      panel: true,
      blur: false,
      child: Material(
        color: t.transparent,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Row(
              spacing: 12,
              children: [
                CircleAvatar(
                  backgroundColor: t.colors.bgAccent,
                  radius: 24,
                  child: Icon(Icons.emoji_events, size: 22, color: t.colors.textOnAccent),
                ),
                Expanded(
                  child: Column(
                    spacing: 2,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$count PERSONAL BEST${count == 1 ? '' : 'S'} ${period.interval.toUpperCase()}',
                        style: t.type.overline.accent,
                      ),
                      Text(record.title, style: t.type.body.main),
                      Text(record.detail, style: t.type.caption.secondary),
                    ],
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

class ProgressExerciseList extends StatelessWidget {
  const ProgressExerciseList({
    super.key,
    required this.items,
    this.recordExerciseIds = const {},
    required this.count,
    required this.hasMore,
    this.onShowAll,
    this.imageFor,
    required this.onOpen,
  });
  final ImageProvider? Function(ExerciseProgress)? imageFor;
  final List<ExerciseProgress> items;
  final Set<String> recordExerciseIds;
  final int count;
  final bool hasMore;
  final VoidCallback? onShowAll;
  final ValueChanged<ExerciseProgress> onOpen;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return ProgressPanel(
      child: Column(
        children: [
          if (onShowAll != null)
            Padding(
              padding: const EdgeInsets.only(left: 17, right: 17, top: 17, bottom: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text('EXERCISES', style: t.type.h4.main),
                    Text(
                      recordExerciseIds.isEmpty
                          ? 'Biggest gains this month'
                          : 'Biggest gains this month · ${recordExerciseIds.length} new PBs',
                      style: t.type.caption.secondary,
                    ),
                  ],
                ),
              ),
            ),
          for (final e in items) ...[
            ProgressExerciseRow(
              exercise: e,
              onTap: () => onOpen(e),
              image: imageFor?.call(e),
              isRecord: recordExerciseIds.contains(e.id),
            ),
            if (onShowAll != null || e != items.last) Divider(height: 1, thickness: 1, color: t.colors.borderMain),
          ],
          if (onShowAll != null)
            InkWell(
              onTap: onShowAll,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 13),
                child: Row(
                  children: [
                    Expanded(child: Text('All exercises', style: t.type.body.main)),
                    Text('$count${hasMore ? '+' : ''}', style: t.type.caption.secondary),
                    const SizedBox(width: 8),
                    const _ExerciseChevron(),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

@Preview(name: 'Progress periods')
Widget progressPeriodPreview() => Material(
  child: ProgressPeriodTabs(period: ProgressPeriod.month, onSelect: (_) {}),
);

class _ExerciseChevron extends StatelessWidget {
  const _ExerciseChevron();
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return Assets.uikit.iconWorkoutChevron.svg(
      width: 20,
      height: 20,
      colorFilter: ColorFilter.mode(t.colors.textSecondary, BlendMode.srcIn),
    );
  }
}

class ProgressExerciseRow extends StatelessWidget {
  const ProgressExerciseRow({
    super.key,
    required this.exercise,
    required this.onTap,
    required this.isRecord,
    this.image,
    this.showUnchanged = false,
  });
  final ExerciseProgress exercise;
  final VoidCallback onTap;
  final bool isRecord, showUnchanged;
  final ImageProvider? image;
  @override
  Widget build(BuildContext context) {
    final e = exercise, t = UiKitTheme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        child: Row(
          spacing: 12,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox.square(
                dimension: 56,
                child: image != null || e.imageUrl?.isNotEmpty == true
                    ? Image(
                        image: image ?? CachedNetworkImageProvider(e.imageUrl!),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Icon(Icons.fitness_center, color: t.colors.textSecondary),
                      )
                    : Icon(Icons.fitness_center, color: t.colors.textSecondary),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(e.name, style: t.type.body.main),
                  Text(
                    [
                      if (e.firstValue != null && e.firstValue != e.lastValue) journalMetricNumber(e.firstValue!),
                      if (e.lastValue != null) '${journalMetricNumber(e.lastValue!)} ${e.metric.unit}',
                    ].join(' → '),
                    style: t.type.caption.secondary,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 4,
              children: [
                if (e.change case final c? when c.absolute != 0)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      RotatedBox(
                        quarterTurns: c.absolute < 0 ? 1 : 3,
                        child: Assets.uikit.playTriangle.svg(
                          width: 16,
                          height: 16,
                          colorFilter: ColorFilter.mode(t.colors.textAccent, BlendMode.srcIn),
                        ),
                      ),
                      Text(
                        '${journalMetricNumber(c.absolute.abs())} ${e.metric.unit}',
                        style: t.type.body.accent,
                      ),
                    ],
                  ),
                if (e.change?.absolute == 0 && showUnchanged) Text('No change', style: t.type.body.secondary),
                if (isRecord)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: t.colors.bgAccentSubtle,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text('New PB', style: t.type.caption.accent),
                  ),
              ],
            ),
            _ExerciseChevron(),
          ],
        ),
      ),
    );
  }
}
