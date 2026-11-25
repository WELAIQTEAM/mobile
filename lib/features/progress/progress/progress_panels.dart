import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/progress/progress_statistics.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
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

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class ProgressPeriodTabs extends StatelessWidget {
  const ProgressPeriodTabs({super.key, required this.period, required this.onSelect});
  final ProgressPeriod period;
  final ValueChanged<ProgressPeriod> onSelect;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return UiKitGradientSurface(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Row(
          spacing: 4,
          children: [
            for (final p in ProgressPeriod.values)
              Expanded(
                child: Semantics(
                  selected: p == period,
                  button: true,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    decoration: BoxDecoration(
                      color: p == period ? t.accent : null,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: p == period
                          ? [BoxShadow(color: t.accent.withValues(alpha: .45), blurRadius: 15)]
                          : null,
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => onSelect(p),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Center(
                          child: Text(
                            p.label,
                            style: p == period ? t.text.progressSelectedTab : t.text.progressInactiveTab,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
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

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class ProgressMetricStrip extends StatelessWidget {
  const ProgressMetricStrip({super.key, required this.items});
  final List<(String, String)> items;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return UiKitGradientSurface(
      radius: 20,

      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: IntrinsicHeight(
          child: Row(
            children: [
              for (final (i, m) in items.indexed) ...[
                if (i > 0) VerticalDivider(color: t.glassDivider, width: 1),
                Expanded(
                  child: Column(
                    spacing: 2,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(m.$1, style: t.text.stageTitle),
                      ),
                      Text(m.$2, style: t.text.completionMetricCaption),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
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
      radius: 24,
      solidRimColor: t.accent.withValues(alpha: .45),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Row(
            spacing: 14,
            children: [
              CircleAvatar(
                backgroundColor: t.accent,
                radius: 24,
                child: Icon(Icons.emoji_events, size: 22, color: t.onGold),
              ),
              Expanded(
                child: Column(
                  spacing: 2,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$count PERSONAL BEST${count == 1 ? '' : 'S'} ${period.interval.toUpperCase()}',
                      style: t.text.videoEyebrow,
                    ),
                    Text(record.title, style: t.text.videoDockTitle),
                    Text(record.detail, style: t.text.caption),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class ProgressExerciseList extends StatelessWidget {
  const ProgressExerciseList({
    super.key,
    required this.items,
    required this.expanded,
    required this.count,
    required this.hasMore,
    required this.onToggle,
    required this.onOpen,
  });
  final List<ExerciseProgress> items;
  final int count;
  final bool expanded, hasMore;
  final VoidCallback onToggle;
  final ValueChanged<ExerciseProgress> onOpen;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    Widget arrow() => Assets.uikit.iconWorkoutChevron.svg(
      width: 20,
      height: 20,
      colorFilter: ColorFilter.mode(t.textSecondary, BlendMode.srcIn),
    );
    return UiKitGradientSurface(
      radius: 24,
      child: Column(
        children: [
          for (final e in items) ...[
            InkWell(
              onTap: () => onOpen(e),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                child: Row(
                  spacing: 12,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox.square(
                        dimension: 56,
                        child: e.imageUrl?.isNotEmpty == true
                            ? Image(
                                image: CachedNetworkImageProvider(e.imageUrl!),
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Icon(Icons.fitness_center, color: t.textSecondary),
                              )
                            : Icon(Icons.fitness_center, color: t.textSecondary),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(e.name, style: t.text.videoDockTitle),
                          Text(
                            [
                              if (e.firstValue != null && e.firstValue != e.lastValue)
                                journalMetricNumber(e.firstValue!),
                              if (e.lastValue != null) '${journalMetricNumber(e.lastValue!)} ${e.metric.unit}',
                            ].join(' → '),
                            style: t.text.caption,
                          ),
                        ],
                      ),
                    ),
                    if (e.change case final c?)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(c.absolute < 0 ? Icons.arrow_drop_down : Icons.arrow_drop_up, size: 16, color: t.accent),
                          Text(
                            '${journalMetricNumber(c.absolute.abs())} ${e.metric.unit}',
                            style: t.text.progressDelta,
                          ),
                        ],
                      ),
                    arrow(),
                  ],
                ),
              ),
            ),
            Divider(height: 1, thickness: 1, color: t.glassDivider),
          ],
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 15),
              child: Row(
                children: [
                  Expanded(child: Text(expanded ? 'Most improved' : 'All exercises', style: t.text.completionBody)),
                  Text('$count${hasMore ? '+' : ''}', style: t.text.caption),
                  const SizedBox(width: 8),
                  arrow(),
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
