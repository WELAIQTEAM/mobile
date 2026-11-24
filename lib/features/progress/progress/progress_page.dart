import 'package:fitai/features/progress/progress/progress_panels.dart';
import 'package:fitai/features/progress/progress/progress_volume_card.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_components.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/progress/presentation/progress_loading.dart';
import 'package:fitai/features/progress/progress/progress_initial_params.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_view_model.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class ProgressPage extends StatefulWidget with HasInitialParams {
  const ProgressPage({super.key, required this.initialParams});
  @override
  final ProgressInitialParams initialParams;
  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage>
    with ViewModelStateMixinAuto<ProgressViewState, ProgressViewModel, ProgressPage> {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) {
      final t = UiKitTheme.of(context), summary = state.summary, stats = state.statistics, period = state.period;
      final visibleExercises = state.visibleExercises;
      final scaler = MediaQuery.textScalerOf(context);
      final loading = state.summaryStatus.isNotStarted || state.summaryStatus.isPending;
      Widget section(String title) => Padding(
        padding: const EdgeInsets.only(top: 32, bottom: 12),
        child: Text(title, style: t.text.sectionTitle),
      );
      return UiKitScaffold(
        backgroundColor: t.workoutHeaderSurface,
        appBar: UiKitAppBar(
          showBack: false,
          onBack: null,
          backgroundColor: t.workoutHeaderSurface,
          toolbarHeight: 12 + scaler.scale(12) * 15 / 12 + 4 + scaler.scale(48) * 58 / 48 + 16,
          title: Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(period.interval.toUpperCase(), style: t.text.overviewEyebrow),
                const SizedBox(height: 4),
                Text('PROGRESS', style: t.text.progressHero),
              ],
            ),
          ),
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(26 + scaler.scale(12) * 15 / 12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ProgressPeriodTabs(period: period, onSelect: viewModel.selectPeriod),
            ),
          ),
        ),
        bodyBuilder: (context, insets) => RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (state.expanded && n.depth == 0 && n.metrics.extentAfter < 250) viewModel.loadMore();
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
                  TextButton(onPressed: viewModel.loadSummary, child: const Text('Could not load progress · Retry')),
                if (summary == null && loading)
                  const ProgressChartPlaceholder()
                else if (summary != null && summary.chart.isNotEmpty)
                  ProgressChartUpdating(
                    updating: loading,
                    child: ProgressVolumeCard(summary: summary, averages: stats?.averages),
                  )
                else if (!state.summaryError)
                  Text('Complete a workout to see your progress for this period.', style: t.text.completionBody),
                if (state.statisticsError)
                  TextButton(
                    onPressed: viewModel.loadStatistics,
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
                      onTap: () => viewModel.openExercise(record.exerciseId, record.exerciseName),
                    )
                  else
                    Text('No personal bests this period.', style: t.text.caption),
                ],
                Padding(
                  padding: const EdgeInsets.only(top: 32, bottom: 12),
                  child: Row(
                    children: [
                      Expanded(child: Text('EXERCISES', style: t.text.sectionTitle)),
                      Text(state.expanded ? 'All exercises' : 'Most improved', style: t.text.sectionAction),
                    ],
                  ),
                ),
                if (visibleExercises.isNotEmpty)
                  ProgressExerciseList(
                    items: visibleExercises,
                    expanded: state.expanded,
                    count: state.exercises.length,
                    hasMore: state.hasMore,
                    onToggle: viewModel.toggleExercises,
                    onOpen: (e) => viewModel.openExercise(e.id, e.name),
                  ),
                if (state.listError)
                  TextButton(onPressed: viewModel.loadExercises, child: const Text('Could not load exercises · Retry'))
                else if (state.listStatus.isPending || state.listStatus.isNotStarted)
                  ProgressListPlaceholder(count: state.exercises.isEmpty ? 2 : 1)
                else if (state.exercises.isEmpty)
                  Text('No exercises this period.', style: t.text.caption)
                else if (state.expanded && state.hasMore)
                  TextButton(onPressed: viewModel.loadMore, child: const Text('Load more')),
                if (stats != null && stats.muscles.isNotEmpty) ...[
                  section('${period.interval.toUpperCase()} BY MUSCLE'),
                  UiKitGradientSurface(
                    radius: 24,
                    child: Padding(
                      padding: const EdgeInsets.all(17),
                      child: CompletionMuscles(muscles: stats.muscles, label: 'SHARE OF TOTAL VOLUME'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}
