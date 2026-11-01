import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/presentation/fit_widgets.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/workout_journal/workout_journal_format.dart';
import 'package:fitai/features/workouts/workout_journal_details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/workouts/workout_journal_details/workout_journal_details_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_journal_details/workout_journal_details_view_model.dart';
import 'package:flutter/material.dart';

class WorkoutJournalDetailsPage extends StatefulWidget with HasInitialParams {
  const WorkoutJournalDetailsPage({super.key, required this.initialParams});
  @override
  final WorkoutJournalDetailsInitialParams initialParams;
  @override
  State<WorkoutJournalDetailsPage> createState() => _WorkoutJournalDetailsPageState();
}

class _WorkoutJournalDetailsPageState extends State<WorkoutJournalDetailsPage>
    with
        ViewModelStateMixinAuto<
          WorkoutJournalDetailsViewState,
          WorkoutJournalDetailsViewModel,
          WorkoutJournalDetailsPage
        > {
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Тренировка'),
      leading: IconButton(
        onPressed: viewModel.navigateBack,
        icon: const Icon(Icons.arrow_back),
      ),
    ),
    body: SafeArea(
      child: stateObserver(
        builder: (context, state) {
          final workout = state.workout;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              if (state.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (state.hasError || workout == null)
                TextButton(onPressed: viewModel.load, child: const Text('Не удалось загрузить тренировку. Повторить'))
              else
                ..._content(workout, state),
            ],
          );
        },
      ),
    ),
  );

  List<Widget> _content(Workout workout, WorkoutJournalDetailsViewState state) {
    final date = journalDate(workout);
    final executions = [...workout.executions]..sort((a, b) => (a.position ?? 999999).compareTo(b.position ?? 999999));
    final visible = executions.where((e) => e.sets.any((s) => s.outcome == WorkoutSetOutcome.performed)).toList();
    return [
      if (date != null) Text(journalFullDate(date), style: const TextStyle(color: FitColors.muted, fontSize: 11)),
      const SizedBox(height: 8),
      Text(workout.title, style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 20),
      FitCard(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            _metric(workout.duration == null ? '—' : '${workout.duration!.inMinutes} мин', 'длительность'),
            _metric('${journalSetCount(workout)}', 'подходов'),
            _metric(journalNumber(journalVolume(workout)), 'объём, кг'),
          ],
        ),
      ),
      const SizedBox(height: 20),
      const Text('Выполненные подходы', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
      const SizedBox(height: 10),
      if (visible.isEmpty) const Text('Нет выполненных подходов', style: TextStyle(color: FitColors.muted)),
      for (final execution in visible) ...[
        _exercise(execution, state.exerciseNames[execution.actualExerciseId] ?? 'Упражнение'),
        const SizedBox(height: 10),
      ],
    ];
  }

  Widget _metric(String value, String label) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: FitColors.muted, fontSize: 11)),
      ],
    ),
  );

  Widget _exercise(WorkoutExerciseExecution exercise, String name) {
    final sets = exercise.sets.where((s) => s.outcome == WorkoutSetOutcome.performed).toList()
      ..sort((a, b) => (a.position ?? 999999).compareTo(b.position ?? 999999));
    return FitCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          for (var i = 0; i < sets.length; i++) ...[
            Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: const Color(0x12FFFFFF),
                border: Border.all(color: FitColors.border),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Row(
                children: [
                  Text('Подход ${i + 1}', style: const TextStyle(color: FitColors.muted, fontSize: 10)),
                  const Spacer(),
                  Flexible(
                    child: Text(
                      _setValue(sets[i]),
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            if (i < sets.length - 1) const SizedBox(height: 6),
          ],
        ],
      ),
    );
  }

  String _setValue(WorkoutSetExecution set) {
    final values = <String>[
      if (set.weightKg != null) '${journalNumber(set.weightKg!)} кг',
      if (set.repetitions != null) '${set.repetitions} повторений',
      if (set.durationSec != null) '${set.durationSec} с',
      if (set.distanceM != null) '${journalNumber(set.distanceM!)} м',
    ];
    return values.isEmpty ? 'Выполнен' : values.join(' × ');
  }
}
