import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:fitai/features/workouts/workout_journal/workout_journal_format.dart';
import 'package:fitai/features/workouts/workout_journal/workout_journal_initial_params.dart';
import 'package:fitai/features/workouts/workout_journal/workout_journal_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_journal/workout_journal_view_model.dart';
import 'package:flutter/material.dart';

class WorkoutJournalPage extends StatefulWidget with HasInitialParams {
  const WorkoutJournalPage({super.key, required this.initialParams});
  @override
  final WorkoutJournalInitialParams initialParams;
  @override
  State<WorkoutJournalPage> createState() => _WorkoutJournalPageState();
}

class _WorkoutJournalPageState extends State<WorkoutJournalPage>
    with ViewModelStateMixinAuto<WorkoutJournalViewState, WorkoutJournalViewModel, WorkoutJournalPage> {
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: stateObserver(
        builder: (context, state) {
          if (state.isLoading && state.workouts.isEmpty) return const Center(child: CircularProgressIndicator());
          if (state.hasError && state.workouts.isEmpty) {
            return Center(
              child: TextButton(onPressed: viewModel.load, child: const Text('Не удалось загрузить журнал. Повторить')),
            );
          }
          final groups = <String, List<WorkoutSummary>>{};
          for (final workout in state.workouts) {
            final date = journalDate(workout);
            groups.putIfAbsent(date == null ? 'Без даты' : journalMonth(date), () => []).add(workout);
          }
          return RefreshIndicator(
            onRefresh: viewModel.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(left: 20, top: 8, right: 20, bottom: MediaQuery.paddingOf(context).bottom + 24),
              children: [
                Text('Журнал', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                const Text(
                  'Ваш прогресс, тренировка за тренировкой.',
                  style: TextStyle(color: FitColors.muted, fontSize: 15),
                ),
                const SizedBox(height: 20),
                if (state.workouts.isEmpty)
                  const Text('Завершённых тренировок пока нет.', style: TextStyle(color: FitColors.muted)),
                for (final group in groups.entries) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(group.key, style: const TextStyle(fontSize: 17)),
                      Text(
                        journalCount(group.value.length),
                        style: const TextStyle(color: FitColors.muted, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  for (final workout in group.value) ...[
                    _workoutCard(workout, state),
                    const SizedBox(height: 10),
                  ],
                  const SizedBox(height: 10),
                ],
              ],
            ),
          );
        },
      ),
    ),
  );

  Widget _workoutCard(WorkoutSummary workout, WorkoutJournalViewState state) {
    final date = journalDate(workout);
    final detail = state.details[workout.id];
    final metrics = <String>[
      if (workout.duration != null) '${workout.duration!.inMinutes} мин',
      if (detail != null) '${journalSetCount(detail)} подходов',
      if (detail != null && journalVolume(detail) > 0) '${journalNumber(journalVolume(detail))} кг',
    ];
    return Material(
      color: FitColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => viewModel.openDetails(workout.id),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: FitColors.border),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 36,
                child: Column(
                  children: [
                    Text(
                      date == null ? '—' : '${date.day}',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      date == null ? '' : journalWeekday(date),
                      style: const TextStyle(color: FitColors.muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text(workout.title, style: const TextStyle(fontSize: 14))),
                        if (date != null)
                          Text(journalTime(date), style: const TextStyle(color: FitColors.muted, fontSize: 11)),
                      ],
                    ),
                    if (metrics.isNotEmpty) ...[
                      const SizedBox(height: 5),
                      Text(metrics.join(' · '), style: const TextStyle(color: FitColors.muted, fontSize: 11)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.chevron_right, color: FitColors.muted, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}
