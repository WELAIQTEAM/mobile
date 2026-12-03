import 'package:fitai/features/home/home/home_program_header.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/progress/progress_panels.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/progress/progress/progress_week_widgets.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/calendar/calendar_day_item.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class ProgressLayout extends StatelessWidget {
  const ProgressLayout({
    super.key,
    required this.state,
    required this.onRefresh,
    required this.onChangeWeek,
    required this.onMetric,
    required this.onHistory,
    required this.onExercises,
    required this.onShowAll,
    required this.onOpen,
    this.imageFor,
  });
  final ProgressViewState state;
  final ValueChanged<int> onChangeWeek;
  final ValueChanged<ProgressMeasure> onMetric;
  final Future<void> Function() onRefresh;
  final VoidCallback onHistory, onExercises, onShowAll;
  final void Function(String, String) onOpen;
  final ImageProvider? Function(ExerciseProgress)? imageFor;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context), w = state.week, stats = state.statistics, exercises = state.visibleExercises;
    final today = w?.today ?? progressDay(DateTime.now(), 0);
    return UiKitScaffold(
      backgroundColor: t.colors.bgMain,
      appBar: UiKitAppBar(
        showBack: false,
        onBack: null,
        backgroundColor: t.colors.bgMain,
        toolbarHeight: 32 + MediaQuery.textScalerOf(context).scale(72),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 4,
          children: [
            Text(HomeProgramHeader.weekLabel, style: t.type.overline.accent),
            Text('PROGRESS', style: t.type.progressHero.main),
          ],
        ),
      ),
      bodyBuilder: (_, insets) => RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.only(
            top: insets.top,
            left: insets.left + 16,
            right: insets.right + 16,
            bottom: insets.bottom + 24,
          ),
          children: [
            if (w != null) ...[
              WeekSwitcher(week: w, onChange: onChangeWeek, height: 44),
              const SizedBox(height: 16),
              WeekCard(
                onTap: onHistory,
                child: Column(
                  spacing: 12,
                  children: [
                    WeekCardTitle(
                      '${w.workouts} OF ${HomeProgramHeader.weeklyTarget} WORKOUTS',
                      subtitle: HomeProgramHeader.weeklyTarget > w.workouts
                          ? '${HomeProgramHeader.weeklyTarget - w.workouts} more to reach your weekly goal'
                          : null,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (var i = 0; i < 7; i++)
                          Flexible(
                            child: CalendarDayItem(
                              weekday: progressDays[i],
                              day: '${progressDay(w.start, i).day}',
                              isSelected: progressDay(w.start, i) == today,
                              isPast: progressDay(w.start, i).isBefore(today),
                              done: w.finishedDays.contains(progressDay(w.start, i)),
                              planned: w.scheduledDays.contains(progressDay(w.start, i)),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              WeekCard(onTap: () => onMetric(ProgressMeasure.muscles), child: const WeekCardTitle('SETS PER MUSCLE')),
              const SizedBox(height: 32),
            ],
            if (stats?.latest case final record?) ...[
              ProgressRecordCard(
                record: record,
                count: stats!.records,
                period: state.period,
                onTap: () => onOpen(record.exerciseId, record.exerciseName),
              ),
              const SizedBox(height: 32),
            ],
            if (w != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  for (final m in [ProgressMeasure.volume, ProgressMeasure.sets])
                    Expanded(
                      child: WeekMetricCard(week: w, measure: m, onTap: () => onMetric(m)),
                    ),
                ],
              ),
            const SizedBox(height: 48),
            Text('PROGRAM', style: t.type.h2.main),
            const SizedBox(height: 8),
            if (exercises.isNotEmpty || state.exercises.isNotEmpty || state.hasMore)
              ProgressExerciseList(
                items: exercises,
                recordExerciseIds: stats?.recordExerciseIds ?? const {},
                imageFor: imageFor,
                count: state.exercises.length,
                hasMore: state.hasMore,
                onShowAll: onShowAll,
                onOpen: (e) => onOpen(e.id, e.name),
              )
            else if (state.listStatus.isFulfilled && !state.listError)
              Text('No exercises this month.', style: t.type.bodySmall.secondary),
            if (state.listError) TextButton(onPressed: onExercises, child: const Text('Retry exercises')),
            if (state.summaryError || state.statisticsError)
              TextButton(onPressed: onRefresh, child: const Text('Retry progress')),
            if (w != null) ...[
              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(child: Text('HISTORY', style: t.type.h2.main)),
                  TextButton(
                    onPressed: onHistory,
                    child: Text('All workouts', style: t.type.caption.accent),
                  ),
                ],
              ),
              _HistoryCard(week: w, today: today, onTap: onHistory),
            ],
          ],
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.week, required this.today, required this.onTap});
  String _comparison(int difference, bool current) {
    final period = current ? 'this time last month' : 'the previous month';
    if (difference == 0) return 'Same as $period';
    return '${difference.abs()} ${difference > 0 ? 'more' : 'fewer'} than $period';
  }

  final ProgressWeek week;
  final DateTime today;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context), month = week.month;
    final first = DateTime(month.year, month.month), days = DateTime(month.year, month.month + 1, 0).day;
    final current = month.year == today.year && month.month == today.month;
    return WeekCard(
      onTap: onTap,
      child: Column(
        spacing: 8,
        children: [
          WeekCardTitle(
            current ? 'MONTH SO FAR' : progressMonths[month.month - 1].toUpperCase(),
            subtitle:
                '${week.monthTotal} workouts · ${_comparison(week.monthTotal - week.previousMonthCount, current)}',
          ),
          Row(
            children: [
              for (final day in progressDays)
                Expanded(
                  child: Text(day, textAlign: TextAlign.center, style: t.type.caption.secondary),
                ),
            ],
          ),
          for (var offset = 1 - first.weekday; offset < days; offset += 7)
            Row(
              children: [
                for (var column = 1; column <= 7; column++)
                  Expanded(
                    child: SizedBox(
                      height: 36,
                      child: Builder(
                        builder: (_) {
                          final d = offset + column;
                          if (d < 1 || d > days) return const SizedBox.shrink();
                          final done = week.monthCounts.containsKey(d), selected = current && d == today.day;
                          return Center(
                            child: Container(
                              width: 38,
                              decoration: BoxDecoration(
                                color: selected ? t.colors.bgAccent : null,
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$d',
                                    style: selected
                                        ? t.type.h4.onAccent
                                        : done
                                        ? t.type.h4.main
                                        : t.type.h4.secondary,
                                  ),
                                  if (done)
                                    Container(
                                      width: 4,
                                      height: 4,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: selected ? t.colors.textOnAccent : t.colors.bgAccent,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
