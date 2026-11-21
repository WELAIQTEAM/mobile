import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/presentation/progress_format.dart';
import 'package:fitai/features/progress/presentation/progress_loading.dart';
import 'package:fitai/features/progress/progress/progress_initial_params.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_view_model.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/chart/ui_kit_progress_chart.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_exercise_progress.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/components/tabs/ui_kit_tabs.dart';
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
      final theme = UiKitTheme.of(context);
      final summary = state.summary;
      final summaryLoading = state.summaryStatus.isPending || state.summaryStatus.isNotStarted;
      return UiKitScaffold(
        backgroundColor: theme.background,
        appBar: UiKitAppBar(
          onBack: null,
          showBack: false,
          blur: true,
          title: Text('Прогресс', style: theme.text.s28.w700.primary),
          bottom: PreferredSize(
            preferredSize: Size.fromHeight(MediaQuery.textScalerOf(context).scale(12) * 16 / 12 + 28),
            child: Padding(
              padding: EdgeInsets.only(
                left: MediaQuery.paddingOf(context).left + 16,
                top: 8,
                right: MediaQuery.paddingOf(context).right + 16,
                bottom: 4,
              ),
              child: UiKitTabs<ProgressPeriod>(
                items: const {
                  ProgressPeriod.week: 'Неделя',
                  ProgressPeriod.month: 'Месяц',
                  ProgressPeriod.threeMonths: '3 месяца',
                  ProgressPeriod.allTime: 'Всё время',
                },
                selected: state.period,
                onSelected: viewModel.selectPeriod,
              ),
            ),
          ),
        ),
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
                right: insets.right + 16,
                top: insets.top + 16,
                bottom: insets.bottom + 24,
              ),
              children: [
                if (state.summaryError)
                  TextButton(
                    onPressed: viewModel.loadSummary,
                    child: Text(
                      summary == null
                          ? 'Не удалось загрузить сводку. Повторить'
                          : 'Не удалось обновить сводку. Показаны предыдущие данные. Повторить',
                    ),
                  ),
                if (summaryLoading && (summary == null || summary.chart.isEmpty))
                  const ProgressChartPlaceholder()
                else if (summary != null && summary.chart.isNotEmpty)
                  ProgressChartUpdating(
                    updating: summaryLoading,
                    child: UiKitProgressChart(
                      title: 'Общий объём',
                      value: summary.changePercent == null
                          ? ''
                          : '${summary.changePercent! > 0 ? '+' : ''}${progressNumber(summary.changePercent!)}%',
                      subtitle: 'Всего ${progressNumber(summary.totalLiftedKg)} кг',
                      values: summary.chart.map((point) => point.valueKg).toList(growable: false),
                      labels: summary.chart.map((point) => progressDate(point.fromMs)).toList(growable: false),
                    ),
                  )
                else if (summary != null && !state.summaryError)
                  Text(
                    'За этот период данных пока нет. Проведите тренировку, чтобы увидеть прогресс.',
                    style: theme.text.s14.w400.primary,
                  ),
                if (summaryLoading) ...[
                  const SizedBox(height: 24),
                  Text('Лучший прогресс', style: theme.text.s16.w700.primary),
                  const SizedBox(height: 12),
                  const ProgressListPlaceholder(count: 2),
                ] else if (summary != null && !state.summaryError) ...[
                  if (summary.best.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text('Лучший прогресс', style: theme.text.s16.w700.primary),
                    const SizedBox(height: 12),
                    for (final exercise in summary.best) ...[_exerciseProgress(exercise), const SizedBox(height: 12)],
                  ],
                ],
                const SizedBox(height: 24),
                Text('Все упражнения', style: theme.text.s16.w700.primary),
                const SizedBox(height: 12),
                for (final exercise in state.exercises) ...[_exerciseProgress(exercise), const SizedBox(height: 12)],
                if (state.listStatus.isPending || state.listStatus.isNotStarted)
                  ProgressListPlaceholder(count: state.exercises.isEmpty ? 3 : 1)
                else if (state.listError)
                  TextButton(
                    onPressed: viewModel.loadExercises,
                    child: const Text('Не удалось загрузить упражнения. Повторить'),
                  )
                else if (state.exercises.isEmpty)
                  Text(
                    'За этот период упражнений нет. Проведите тренировку, чтобы увидеть прогресс.',
                    style: theme.text.s14.w400.primary,
                  )
                else if (state.hasMore)
                  TextButton(onPressed: viewModel.loadMore, child: const Text('Загрузить ещё')),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _exerciseProgress(ExerciseProgress exercise) {
    final first = exercise.firstValue;
    final last = exercise.lastValue;
    final change = exercise.change;
    final url = exercise.imageUrl;
    return UiKitExerciseProgress(
      title: exercise.name,
      subtitle: first == null || last == null
          ? 'Нет данных'
          : first == last
          ? progressMetric(first, exercise.metric)
          : '${progressMetric(first, exercise.metric)} → ${progressMetric(last, exercise.metric)}',
      image: url == null || url.isEmpty ? null : CachedNetworkImageProvider(url),
      values: exercise.chart.map((point) => point.value).toList(growable: false),
      changeLabel: change == null ? null : progressChange(change, exercise.metric),
      isNegative: change != null && change.absolute < 0,
      onTap: () => viewModel.openExercise(exercise.id, exercise.name),
    );
  }
}
