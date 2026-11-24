import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/progress/progress/progress_panels.dart';
import 'package:fitai/features/progress/presentation/progress_loading.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_history_chart.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_history_sessions.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_presentation_view_state.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_view_model.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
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
      final t = UiKitTheme.of(context),
          details = state.details,
          exercise = details?.exercise,
          best = details?.personalBest;
      final sessions = state.sessions;
      final pending = state.detailsStatus.isPending || state.detailsStatus.isNotStarted;
      final picture = exercise?.imageUrl;
      final placeholder = ColoredBox(
        color: t.surface,
        child: Icon(Icons.fitness_center, color: t.textSecondary),
      );
      return UiKitScaffold(
        backgroundColor: t.workoutHeaderSurface,
        appBar: UiKitAppBar(
          toolbarHeight: 68,
          leadingWidth: 76,
          onBack: viewModel.navigateBack,
          backgroundColor: t.workoutHeaderSurface,
          backButton: UiKitGradientSurface(
            child: IconButton(
              style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              tooltip: 'Back',
              onPressed: viewModel.navigateBack,
              icon: const Icon(Icons.chevron_left, size: 22),
              constraints: const BoxConstraints.tightFor(width: 44, height: 44),
            ),
          ),
          actions: [
            UiKitGradientSurface(
              child: SizedBox.square(
                dimension: 44,
                child: PopupMenuButton<String>(
                  tooltip: 'Exercise actions',
                  icon: const Icon(Icons.more_horiz, size: 20),
                  onSelected: (_) => viewModel.refresh(),
                  itemBuilder: (_) => const [PopupMenuItem(value: 'refresh', child: Text('Refresh'))],
                ),
              ),
            ),
          ],
        ),
        bodyBuilder: (context, insets) => RefreshIndicator(
          onRefresh: viewModel.refresh,
          child: NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.depth == 0 && n.metrics.extentAfter < 250) viewModel.loadMore();
              return false;
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(
                left: insets.left + 16,
                right: insets.right + 16,
                top: insets.top + 4,
                bottom: insets.bottom + 24,
              ),
              children: [
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: SizedBox.square(
                        dimension: 72,
                        child: picture == null || picture.isEmpty
                            ? placeholder
                            : Image(
                                image: CachedNetworkImageProvider(picture),
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => placeholder,
                              ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (state.muscleLabel.isNotEmpty)
                            Text(state.muscleLabel.toUpperCase(), style: t.text.programEyebrow),
                          Text((exercise?.name ?? state.exerciseName).toUpperCase(), style: t.text.sectionTitle),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ProgressPeriodTabs(period: state.period, onSelect: viewModel.selectPeriod),
                const SizedBox(height: 16),
                if (state.detailsError)
                  TextButton(
                    onPressed: viewModel.loadDetails,
                    child: const Text('Could not load exercise progress · Retry'),
                  ),
                if (exercise != null && exercise.chart.isNotEmpty)
                  ProgressChartUpdating(
                    updating: pending,
                    child: ExerciseHistoryChart(exercise: exercise, reps: state.latestReps),
                  )
                else if (pending)
                  const ProgressChartPlaceholder(compact: true)
                else if (!state.detailsError)
                  Text('No chart data for this period.', style: t.text.caption),
                if (details != null) ...[
                  const SizedBox(height: 16),
                  ProgressMetricStrip(
                    items: [
                      (
                        historySetLabel(
                          kg: best?.weightKg,
                          reps: best?.reps,
                          seconds: best?.durationSec,
                          distance: best?.distanceM,
                        ).replaceAll(' × ', '×'),
                        'Best set',
                      ),
                      (state.estimatedMaxKg == null ? '—' : '${state.estimatedMaxKg} KG', 'Est. 1RM'),
                      ('${details.workoutCount}', 'Sessions'),
                      (state.totalReps?.toString() ?? '—', 'Reps'),
                    ],
                  ),
                ],
                const SizedBox(height: 32),
                Text('HISTORY', style: t.text.sectionTitle),
                const SizedBox(height: 12),
                if (sessions.isNotEmpty)
                  UiKitGradientSurface(
                    radius: 24,

                    child: Column(
                      children: [
                        for (final (i, sets) in sessions.indexed) ...[
                          if (i > 0) Divider(height: 1, thickness: 1, color: t.glassDivider),
                          ExerciseHistorySession(
                            sets: sets,
                            best: best,
                            skipped: state.skippedByWorkout[sets.first.workoutId] ?? 0,
                          ),
                        ],
                      ],
                    ),
                  ),
                if (state.setsError)
                  TextButton(onPressed: viewModel.loadSets, child: const Text('Could not load history · Retry'))
                else if (state.setsStatus.isPending || state.setsStatus.isNotStarted)
                  ProgressListPlaceholder(history: true, count: sessions.isEmpty ? 3 : 1)
                else if (sessions.isEmpty)
                  Text('No sets recorded for this period.', style: t.text.caption)
                else if (state.hasMore)
                  TextButton(onPressed: viewModel.loadMore, child: const Text('Load more')),
              ],
            ),
          ),
        ),
      );
    },
  );
}
