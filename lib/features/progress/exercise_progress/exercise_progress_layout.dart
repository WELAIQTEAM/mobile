import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/progress/progress_panel.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/progress/progress/progress_panels.dart';
import 'package:fitai/features/progress/presentation/progress_loading.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_history_chart.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_history_sessions.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_presentation_view_state.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class ExerciseProgressLayout extends StatelessWidget {
  const ExerciseProgressLayout({
    super.key,
    required this.state,
    required this.onBack,
    required this.onSelect,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onDetails,
    required this.onSets,
    this.image,
  });
  final ExerciseProgressViewState state;
  final VoidCallback onBack, onLoadMore, onDetails, onSets;
  final ValueChanged<ProgressPeriod> onSelect;
  final Future<void> Function() onRefresh;
  final ImageProvider? image;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context),
        details = state.details,
        exercise = details?.exercise,
        best = details?.personalBest;
    final sessions = state.sessions;
    final pending = state.detailsStatus.isPending || state.detailsStatus.isNotStarted;
    final picture = exercise?.imageUrl;
    final placeholder = ColoredBox(
      color: t.colors.bgSecondary,
      child: Icon(Icons.fitness_center, color: t.colors.textSecondary),
    );
    return UiKitScaffold(
      backgroundColor: t.colors.bgMain,
      appBar: UiKitAppBar(
        toolbarHeight: 68,
        leadingWidth: 76,
        onBack: onBack,
        backgroundColor: t.colors.bgMain,
        backButton: UiKitGradientSurface(
          child: IconButton(
            style: IconButton.styleFrom(tapTargetSize: MaterialTapTargetSize.shrinkWrap),
            tooltip: 'Back',
            onPressed: onBack,
            icon: Assets.uikit.chevronRight.svg(
              width: 22,
              height: 22,
              colorFilter: ColorFilter.mode(t.colors.textMain, BlendMode.srcIn),
            ),
            constraints: const BoxConstraints.tightFor(width: 44, height: 44),
          ),
        ),
        actions: [
          UiKitGradientSurface(
            child: SizedBox.square(
              dimension: 44,
              child: PopupMenuButton<String>(
                tooltip: 'Exercise actions',
                icon: Assets.uikit.iconMore.svg(
                  width: 20,
                  height: 20,
                  colorFilter: ColorFilter.mode(t.colors.textMain, BlendMode.srcIn),
                ),
                onSelected: (_) => onRefresh(),
                itemBuilder: (_) => const [PopupMenuItem(value: 'refresh', child: Text('Refresh'))],
              ),
            ),
          ),
        ],
      ),
      bodyBuilder: (context, insets) => RefreshIndicator(
        onRefresh: onRefresh,
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (n.depth == 0 && n.metrics.extentAfter < 250) onLoadMore();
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
                      child: image == null && (picture == null || picture.isEmpty)
                          ? placeholder
                          : Image(
                              image: image ?? CachedNetworkImageProvider(picture!),
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => placeholder,
                            ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (state.muscleLabel.isNotEmpty) ...[
                          Text(state.muscleLabel.toUpperCase(), style: t.type.overline.accent),
                          const SizedBox(height: 2),
                        ],
                        Text((exercise?.name ?? state.exerciseName).toUpperCase(), style: t.type.h2.main),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ProgressPeriodTabs(period: state.period, onSelect: onSelect),
              const SizedBox(height: 16),
              if (state.detailsError)
                TextButton(
                  onPressed: onDetails,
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
                Text('No chart data for this period.', style: t.type.caption.secondary),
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
              Text('HISTORY', style: t.type.h2.main),
              const SizedBox(height: 8),
              if (sessions.isNotEmpty)
                ProgressPanel(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    child: Column(
                      children: [
                        for (final (i, sets) in sessions.indexed) ...[
                          if (i > 0) Divider(height: 1, thickness: 1, color: t.colors.borderMain),
                          ExerciseHistorySession(
                            sets: sets,
                            best: best,
                            skipped: state.skippedByWorkout[sets.first.workoutId] ?? 0,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              if (state.setsError)
                TextButton(onPressed: onSets, child: const Text('Could not load history · Retry'))
              else if (state.setsStatus.isPending || state.setsStatus.isNotStarted)
                ProgressListPlaceholder(history: true, count: sessions.isEmpty ? 3 : 1)
              else if (sessions.isEmpty)
                Text('No sets recorded for this period.', style: t.type.caption.secondary)
              else if (state.hasMore)
                TextButton(onPressed: onLoadMore, child: const Text('Load more')),
            ],
          ),
        ),
      ),
    );
  }
}
