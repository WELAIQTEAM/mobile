import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/progress/progress_panel.dart';
import 'package:fitai/features/progress/progress/progress_panels.dart';
import 'package:fitai/features/progress/progress/progress_volume_card.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_components.dart';
import 'package:fitai/features/progress/presentation/progress_loading.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class ProgressLayout extends StatelessWidget {
  const ProgressLayout({
    super.key,
    required this.state,
    required this.onSelect,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onSummary,
    required this.onStatistics,
    required this.onExercises,
    required this.onToggle,
    required this.onOpen,
    this.imageFor,
  });
  final ProgressViewState state;
  final ValueChanged<ProgressPeriod> onSelect;
  final Future<void> Function() onRefresh;
  final VoidCallback onLoadMore, onSummary, onStatistics, onExercises, onToggle;
  final void Function(String, String) onOpen;
  final ImageProvider? Function(ExerciseProgress)? imageFor;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context), summary = state.summary, stats = state.statistics, period = state.period;
    final visibleExercises = state.visibleExercises;
    final scaler = MediaQuery.textScalerOf(context);
    final loading = state.summaryStatus.isNotStarted || state.summaryStatus.isPending;
    Widget section(String title) => Padding(
      padding: const EdgeInsets.only(top: 32, bottom: 8),
      child: Text(title, style: t.type.h2.main),
    );
    return UiKitScaffold(
      backgroundColor: t.colors.bgMain,
      appBar: UiKitAppBar(
        showBack: false,
        onBack: null,
        backgroundColor: t.colors.bgMain,
        toolbarHeight: 12 + scaler.scale(11) * 14 / 11 + 4 + scaler.scale(48) * 58 / 48 + 16,
        title: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(period.interval.toUpperCase(), style: t.type.overline.accent),
              const SizedBox(height: 4),
              Text('PROGRESS', style: t.type.progressHero.main),
            ],
          ),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(26 + scaler.scale(12) * 15 / 12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ProgressPeriodTabs(period: period, onSelect: onSelect),
          ),
        ),
      ),
      bodyBuilder: (context, insets) => RefreshIndicator(
        onRefresh: onRefresh,
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (state.expanded && n.depth == 0 && n.metrics.extentAfter < 250) onLoadMore();
            return false;
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.only(
              top: insets.top + 16,
              left: insets.left + 16,
              right: insets.right + 16,
              bottom: insets.bottom + 24,
            ),
            children: [
              if (state.summaryError)
                TextButton(onPressed: onSummary, child: const Text('Could not load progress · Retry')),
              if (summary == null && loading)
                const ProgressChartPlaceholder()
              else if (summary != null && summary.chart.isNotEmpty)
                ProgressChartUpdating(
                  updating: loading,
                  child: ProgressVolumeCard(summary: summary, averages: stats?.averages),
                )
              else if (!state.summaryError)
                Text('Complete a workout to see your progress for this period.', style: t.type.body.main),
              if (state.statisticsError)
                TextButton(
                  onPressed: onStatistics,
                  child: const Text('Could not load workout statistics · Retry'),
                ),
              if (stats != null) ...[
                const SizedBox(height: 16),
                ProgressMetrics(stats: stats),
                section('PERSONAL BESTS'),
                if (stats.latest case final record?)
                  ProgressRecordCard(
                    record: record,
                    count: stats.records,
                    period: period,
                    onTap: () => onOpen(record.exerciseId, record.exerciseName),
                  )
                else
                  Text('No personal bests this period.', style: t.type.caption.secondary),
              ],
              Padding(
                padding: const EdgeInsets.only(top: 32, bottom: 8),
                child: Row(
                  children: [
                    Expanded(child: Text('EXERCISES', style: t.type.h2.main)),
                    Text(state.expanded ? 'All exercises' : 'Most improved', style: t.type.caption.accent),
                  ],
                ),
              ),
              if (visibleExercises.isNotEmpty)
                ProgressExerciseList(
                  items: visibleExercises,
                  imageFor: imageFor,
                  expanded: state.expanded,
                  count: state.exercises.length,
                  hasMore: state.hasMore,
                  onToggle: onToggle,
                  onOpen: (e) => onOpen(e.id, e.name),
                ),
              if (state.listError)
                TextButton(onPressed: onExercises, child: const Text('Could not load exercises · Retry'))
              else if (state.listStatus.isPending || state.listStatus.isNotStarted)
                ProgressListPlaceholder(count: state.exercises.isEmpty ? 2 : 1)
              else if (state.exercises.isEmpty)
                Text('No exercises this period.', style: t.type.caption.secondary)
              else if (state.expanded && state.hasMore)
                TextButton(onPressed: onLoadMore, child: const Text('Load more')),
              if (stats != null && stats.muscles.isNotEmpty) ...[
                section('${period.interval.toUpperCase()} BY MUSCLE'),
                ProgressPanel(
                  child: Padding(
                    padding: const EdgeInsets.all(17),
                    child: CompletionMuscles.progress(muscles: stats.muscles),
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
