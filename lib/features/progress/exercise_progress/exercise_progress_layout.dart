import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_history_chart.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_history_sessions.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_panels.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class ExerciseProgressLayout extends StatelessWidget {
  const ExerciseProgressLayout({
    super.key,
    required this.state,
    required this.onBack,
    required this.onRefresh,
    required this.onLoadMore,
    required this.onDetails,
    required this.onSets,
    this.image,
  });
  final ExerciseProgressViewState state;
  final VoidCallback onBack, onDetails, onSets;
  final Future<void> Function() onRefresh, onLoadMore;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    final details = state.details, best = details?.personalBest, series = state.series;
    final change = series?.changeSinceStart;
    final sessions = state.sessions;
    final picture = details?.exercise.imageUrl;
    final photo = image ?? (picture == null || picture.isEmpty ? null : CachedNetworkImageProvider(picture));
    final placeholder = ColoredBox(
      color: t.colors.bgSecondary,
      child: Icon(Icons.fitness_center, color: t.colors.textSecondary),
    );
    return UiKitScaffold(
      bodyBuilder: (_, insets) => Stack(
        children: [
          Positioned(
            top: 0,
            right: -70,
            width: 320,
            height: 260,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [t.colors.bgAccent.withValues(alpha: .09), t.colors.bgAccent.withValues(alpha: 0)],
                  ),
                ),
              ),
            ),
          ),
          RefreshIndicator(
            onRefresh: onRefresh,
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n.depth == 0 &&
                    n.metrics.axis == Axis.vertical &&
                    n is ScrollUpdateNotification &&
                    (n.scrollDelta ?? 0) > 0 &&
                    n.metrics.extentAfter < 250)
                  onLoadMore();
                return false;
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.only(
                      left: insets.left + 16,
                      right: insets.right + 16,
                      top: insets.top + 12,
                      bottom: insets.bottom + 32,
                    ),
                    sliver: SliverMainAxisGroup(
                      slivers: [
                        SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                spacing: 12,
                                children: [
                                  Tooltip(
                                    message: 'Back',
                                    child: UiKitIconButton(
                                      iconAsset: Assets.uikit.chevronRight.path,
                                      dimension: 44,
                                      label: 'Back',
                                      onPressed: onBack,
                                    ),
                                  ),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: SizedBox.square(
                                      dimension: 48,
                                      child: photo == null
                                          ? placeholder
                                          : Image(
                                              image: photo,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) => placeholder,
                                            ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      spacing: 8,
                                      children: [
                                        if (state.muscleLabel.isNotEmpty)
                                          Text(state.muscleLabel.toUpperCase(), style: t.type.overline.accent),
                                        Text(
                                          (details?.exercise.name ?? state.exerciseName).toUpperCase(),
                                          style: t.type.h2.main,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              if (details != null) ...[
                                const SizedBox(height: 16),
                                ProgressMetricStrip(
                                  plain: true,
                                  items: [
                                    (
                                      best == null
                                          ? '—'
                                          : historySetLabel(
                                              kg: best.weightKg,
                                              reps: best.reps,
                                              seconds: best.durationSec,
                                              distance: best.distanceM,
                                            ),
                                      'Best set',
                                    ),
                                    (state.estimatedMaxKg?.toString() ?? '—', 'kg est. max'),
                                    (
                                      change == null ? '—' : '${change > 0 ? '+' : ''}${journalMetricNumber(change)}',
                                      '${details.exercise.metric.unit} since week 1',
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                              ],
                              if (series != null && series.points.isNotEmpty)
                                ExerciseHistoryChart(
                                  series: series,
                                  loadOlder: state.hasMore && !state.setsError ? onLoadMore : null,
                                )
                              else if (details != null)
                                Text('No chart data yet.', style: t.type.caption.secondary),
                              if (state.detailsError)
                                TextButton(
                                  onPressed: onDetails,
                                  child: const Text('Could not load exercise progress · Retry'),
                                ),
                              const SizedBox(height: 32),
                              Text('HISTORY', style: t.type.h2.main),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                        if (sessions.isNotEmpty)
                          DecoratedSliver(
                            decoration: BoxDecoration(
                              color: t.colors.bgSecondary,
                              border: Border.all(color: t.colors.borderMain),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            sliver: SliverPadding(
                              padding: const EdgeInsets.symmetric(vertical: 1),
                              sliver: SliverList.builder(
                                itemCount: sessions.length,
                                itemBuilder: (_, i) {
                                  final sets = sessions[i];
                                  return Column(
                                    children: [
                                      if (i > 0) Divider(height: 1, thickness: 1, color: t.colors.borderMain),
                                      ExerciseHistorySession(
                                        sets: sets,
                                        best: best,
                                        skipped: state.skippedByWorkout[sets.first.workoutId] ?? 0,
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        SliverToBoxAdapter(
                          child: state.setsError
                              ? TextButton(onPressed: onSets, child: const Text('Could not load history · Retry'))
                              : state.hasMore
                              ? TextButton(onPressed: onLoadMore, child: const Text('Load more'))
                              : sessions.isEmpty && state.setsStatus.isFulfilled
                              ? Text('No sets recorded yet.', style: t.type.caption.secondary)
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
