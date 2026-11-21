import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/presentation/progress_format.dart';
import 'package:fitai/features/progress/presentation/progress_loading.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_presentation_view_state.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_view_model.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/chart/ui_kit_progress_chart.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_history_item.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/components/tabs/ui_kit_tabs.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class ExerciseProgressPage extends StatefulWidget with HasInitialParams {
  const ExerciseProgressPage({super.key, required this.initialParams});
  @override
  final ExerciseProgressInitialParams initialParams;
  @override
  State<ExerciseProgressPage> createState() => _ExerciseProgressPageState();
}

class _ExerciseProgressPageState extends State<ExerciseProgressPage>
    with ViewModelStateMixinAuto<ExerciseProgressViewState, ExerciseProgressViewModel, ExerciseProgressPage> {
  @override
  Widget build(BuildContext context) => stateObserver(
    builder: (context, state) {
      final theme = UiKitTheme.of(context);
      final details = state.details;
      final exercise = details?.exercise;
      final detailsLoading = state.detailsStatus.isPending || state.detailsStatus.isNotStarted;
      final best = detailsLoading || state.detailsError ? null : details?.personalBest;
      final groups = <String, List<ProgressSet>>{};
      for (final set in state.sets) {
        (groups[set.workoutId] ??= []).add(set);
      }
      return UiKitScaffold(
        backgroundColor: theme.background,
        appBar: UiKitAppBar(onBack: viewModel.navigateBack, blur: true),
        bodyBuilder: (context, insets) => RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification.depth == 0 && notification.metrics.extentAfter < 250) viewModel.loadMore();
              return false;
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(
                left: insets.left + 16,
                top: insets.top,
                right: insets.right + 16,
                bottom: insets.bottom + 24,
              ),
              children: [
                if (detailsLoading && details == null)
                  const ProgressDetailsHeaderPlaceholder()
                else
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: exercise?.imageUrl == null || exercise!.imageUrl!.isEmpty
                            ? Container(
                                width: 88,
                                height: 88,
                                color: theme.surface,
                                child: Icon(Icons.fitness_center, color: theme.textSecondary),
                              )
                            : Image(
                                image: CachedNetworkImageProvider(exercise.imageUrl!),
                                width: 88,
                                height: 88,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Container(
                                  width: 88,
                                  height: 88,
                                  color: theme.surface,
                                  child: Icon(Icons.fitness_center, color: theme.textSecondary),
                                ),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(exercise?.name ?? state.exerciseName, style: theme.text.s16.w400.primary),
                            const SizedBox(height: 4),
                            if (exercise?.lastValue != null)
                              Text(
                                progressMetric(exercise!.lastValue!, exercise.metric),
                                style: theme.text.s40.w600.accent,
                              )
                            else if (details != null)
                              Text('Нет данных за период', style: theme.text.s14Muted),
                            if (exercise?.change != null)
                              Text(
                                progressChange(exercise!.change!, exercise.metric),
                                style: exercise.change!.absolute < 0
                                    ? theme.progressNegativeText
                                    : theme.progressChangeText,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 24),
                UiKitTabs<ProgressPeriod>(
                  items: const {
                    ProgressPeriod.week: 'Неделя',
                    ProgressPeriod.month: 'Месяц',
                    ProgressPeriod.threeMonths: '3 месяца',
                    ProgressPeriod.allTime: 'Всё время',
                  },
                  selected: state.period,
                  onSelected: viewModel.selectPeriod,
                ),
                const SizedBox(height: 12),
                if (state.detailsError)
                  TextButton(
                    onPressed: viewModel.loadDetails,
                    child: Text(
                      details == null
                          ? 'Не удалось загрузить прогресс. Повторить'
                          : 'Не удалось обновить прогресс. Показаны предыдущие данные. Повторить',
                    ),
                  ),
                if (detailsLoading && (exercise == null || exercise.chart.isEmpty))
                  const ProgressChartPlaceholder(compact: true)
                else if (exercise != null && exercise.chart.isNotEmpty)
                  ProgressChartUpdating(
                    updating: detailsLoading,
                    child: _ExerciseChart(
                      values: exercise.chart.map((point) => point.value).toList(growable: false),
                      labels: [
                        progressDate(exercise.chart.first.atMs),
                        if (exercise.chart.length > 2) progressDate(exercise.chart[exercise.chart.length ~/ 2].atMs),
                        if (exercise.chart.length > 1) progressDate(exercise.chart.last.atMs),
                      ],
                    ),
                  )
                else if (details != null && !state.detailsError)
                  Text('За этот период данных для графика нет.', style: theme.text.s14.w400.primary),
                if (detailsLoading) ...[
                  const SizedBox(height: 12),
                  const ProgressStatisticsPlaceholder(),
                ] else if (details != null && !state.detailsError) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _Statistic(
                          isRecord: true,
                          label: 'Личный рекорд',
                          value: best == null
                              ? 'Нет данных'
                              : progressSetValues(
                                  weightKg: best.weightKg,
                                  reps: best.reps,
                                  durationSec: best.durationSec,
                                  distanceM: best.distanceM,
                                ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _Statistic(isRecord: false, label: 'Тренировок', value: '${details.workoutCount}'),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 32),
                Text('История', style: theme.text.s16.w700.primary),
                const SizedBox(height: 12),
                for (final group in groups.values)
                  UiKitExerciseHistoryItem(
                    date: progressDate(group.first.workoutStartedAtMs),
                    workout: group.first.workoutTitle,
                    sets: [
                      for (final set in group)
                        '${set.kind == 'warmup' ? 'Разм. ' : ''}${progressSetValues(weightKg: set.weightKg, reps: set.reps, durationSec: set.durationSec, distanceM: set.distanceM)}',
                    ],
                    bestLabel: best != null && group.any((set) => set.id == best.setId) ? 'Личный рекорд' : null,
                  ),
                if (state.setsStatus.isPending || state.setsStatus.isNotStarted)
                  ProgressListPlaceholder(history: true, count: state.sets.isEmpty ? 3 : 1)
                else if (state.setsError)
                  TextButton(
                    onPressed: viewModel.loadSets,
                    child: const Text('Не удалось загрузить историю. Повторить'),
                  )
                else if (state.sets.isEmpty)
                  Text('За этот период выполненных подходов нет.', style: theme.text.s14.w400.primary)
                else if (state.hasMore)
                  TextButton(onPressed: viewModel.loadMore, child: const Text('Загрузить ещё')),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _ExerciseChart extends StatelessWidget {
  const _ExerciseChart({required this.values, required this.labels});
  final List<double> values;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final min = values.reduce((a, b) => a < b ? a : b);
    final max = values.reduce((a, b) => a > b ? a : b);
    final middle = (min + max) / 2;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.chartBorder),
        gradient: LinearGradient(
          colors: [theme.background.withValues(alpha: .12), theme.accent.withValues(alpha: .12)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Прогресс', style: theme.text.s16.w600.primary),
          const SizedBox(height: 12),
          SizedBox(
            height: 134,
            child: Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_format(max), style: theme.chartLabelText),
                      Text(_format(middle), style: theme.chartLabelText),
                      Text(_format(min), style: theme.chartLabelText),
                    ],
                  ),
                ),
                Expanded(
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          for (var i = 0; i < 3; i++) Divider(height: 1, thickness: .4, color: theme.overlayBright),
                        ],
                      ),
                      UiKitSparkline(values: values, showGrid: true),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final label in labels) Text(label, style: theme.chartLabelText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _format(double value) =>
      value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(1).replaceAll('.', ',');
}

class _Statistic extends StatelessWidget {
  const _Statistic({required this.isRecord, required this.label, required this.value});
  final bool isRecord;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: theme.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          ClipRect(
            child: SizedBox.square(
              dimension: 32,
              child: Stack(
                children: [
                  Positioned(
                    left: (isRecord ? -.1163 : -1.3067) * 32,
                    top: (isRecord ? -.123 : -.1472) * 32,
                    width: (isRecord ? 2.4268 : 2.4402) * 32,
                    height: (isRecord ? 1.2117 : 1.2201) * 32,
                    child: Assets.uikit.progressStatistics.image(fit: BoxFit.fill, excludeFromSemantics: true),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: theme.text.s12Muted, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(value, style: theme.text.s14.w400.primary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
