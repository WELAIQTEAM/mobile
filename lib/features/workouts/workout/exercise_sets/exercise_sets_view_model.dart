import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_progress.dart';
import 'package:fitai/features/workouts/presentation/log_workout_set_failure_displayable_error.dart';
import 'package:fitai/core/core.dart';
import 'package:fitai/features/workouts/domain/model/change_workout_set_input_result.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/domain/use_cases/add_extra_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/change_workout_set_input_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/log_workout_set_use_case.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';

class ExerciseSetsViewModel extends AppCubit<ExerciseSetsViewState> with SubscriptionsMixin<ExerciseSetsViewState> {
  ExerciseSetsViewModel(
    super.initialState,
    this._workout,
    this._logSetUseCase,
    this._addExtraSetUseCase,
    this._changeSetInputUseCase,
  );

  final WorkoutViewModel _workout;
  final LogWorkoutSetUseCase _logSetUseCase;
  final AddExtraWorkoutSetUseCase _addExtraSetUseCase;
  final ChangeWorkoutSetInputUseCase _changeSetInputUseCase;

  ExerciseSetsPresentationViewState get _presentation => state as ExerciseSetsPresentationViewState;
  String get exerciseId => _presentation.exerciseId;
  WorkoutPresentationViewState get _current => _workout.sessionState;

  int get exerciseIndex => _current.exercises.indexWhere((item) => item.planned.id == exerciseId);

  @override
  void onInit() {
    this << _workout.stream.listen(_onWorkoutChanged);
    _onWorkoutChanged(_workout.state);
  }

  void _onWorkoutChanged(WorkoutViewState _) {
    final next = _workout.state;
    final previous = state.workout;
    if (identical(previous.workout, next.workout) &&
        identical(previous.exercises, next.exercises) &&
        identical(previous.extraSetInputs, next.extraSetInputs) &&
        identical(previous.recalledMetrics, next.recalledMetrics) &&
        identical(previous.setInputs, next.setInputs) &&
        previous.exerciseIndex == next.exerciseIndex &&
        previous.setNumber == next.setNumber &&
        previous.phase == next.phase &&
        previous.showsRecordedSet == next.showsRecordedSet &&
        previous.isBusy == next.isBusy) {
      return;
    }
    if (isClosed) return;
    if (!identical(previous.workout, next.workout)) {
      final recorded = [
        for (final execution in next.workout?.executions ?? [])
          if (execution.plannedExerciseId == exerciseId) ...execution.sets,
      ];
      final ids = {for (final set in recorded) set.id};
      final results = {..._presentation.logResults}
        ..removeWhere(
          (_, status) => ids.contains(status.result?.getSuccess()),
        );
      emit(
        _presentation.copyWith(
          workout: next,
          logResults: Map.unmodifiable(results),
          postedExtras: List.unmodifiable(_presentation.postedExtras.where((set) => !ids.contains(set.id))),
        ),
      );
    } else {
      emit(_presentation.copyWith(workout: next));
    }
  }

  Future<void> logSet(int index) async {
    final selectedIndex = exerciseIndex;
    if (selectedIndex < 0) return;
    final exercise = _current.exercises[selectedIndex].planned;
    final sets = exercise.sessionSets;
    if (index < 0 || index >= sets.length) return;
    if (state.postedExecutionId(exercise.id, sets[index].id) == null) {
      await _log(PlannedWorkoutSetInputTarget(exercise.id, sets[index].id));
    }
  }

  Future<void> logExtra(int id) => _log(ExtraWorkoutSetInputTarget(exerciseId, id));

  Future<void> removeSet(String executionId, {String? plannedSetId}) async {
    final removed = await _workout.removeSetExecution(executionId, plannedSetId: plannedSetId);
    if (!removed || isClosed) return;
    if (plannedSetId == null) {
      emit(
        _presentation.copyWith(
          postedExtras: List.unmodifiable(_presentation.postedExtras.where((set) => set.id != executionId)),
        ),
      );
      return;
    }
    final key = PlannedWorkoutSetInputTarget(exerciseId, plannedSetId).statusKey;
    emit(_presentation.copyWith(logResults: Map.unmodifiable({..._presentation.logResults}..remove(key))));
  }

  void addSet() {
    if (_current.isBusy) return;
    final existingInputs = _current.extraSetInputs;
    final inputs = _addExtraSetUseCase.execute(
      workout: _current.workout,
      exercises: _current.exercises,
      exerciseIndex: exerciseIndex,
      currentExerciseIndex: _current.exerciseIndex,
      currentWeightKg: _current.weightKg,
      currentRepetitions: _current.repetitions,
      extraSetInputs: existingInputs,
    );
    if (!identical(inputs, existingInputs)) _workout.updateExtraSetInputs(inputs);
  }

  void recallSet(WorkoutHistorySet value) {
    final workout = _current;
    if (exerciseIndex < 0 ||
        exerciseIndex != workout.exerciseIndex ||
        workout.isBusy ||
        workout.phase != WorkoutPhase.set ||
        workout.showsRecordedSet) {
      return;
    }
    final set = workout.exercises[exerciseIndex].planned.sessionSets.elementAtOrNull(workout.setIndex);
    if (set == null ||
        workout.listSetOutcomes.containsKey(set.id) ||
        state.isLogging(PlannedWorkoutSetInputTarget(exerciseId, set.id))) {
      return;
    }
    _workout.applyHistorySet(set.id, value);
  }

  void changeSetInput(WorkoutSetInputTarget target, {int? weight, int? repetitions}) {
    if (_current.isBusy) return;
    final result = _changeSetInputUseCase.execute(
      target: target,
      exercises: _current.exercises,
      plannedInputs: _current.setInputs,
      extraInputs: _current.extraSetInputs,
      weight: weight,
      repetitions: repetitions,
    );
    if (result is ChangedPlannedWorkoutSetInput) {
      _workout.updateSetInputs(
        result.inputs,
        editedWeightId: weight != null && target is PlannedWorkoutSetInputTarget ? target.setId : null,
      );
    } else if (result is ChangedExtraWorkoutSetInput) {
      _workout.updateExtraSetInputs(result.inputs);
    }
  }

  Future<void> _log(WorkoutSetInputTarget target) async {
    final workout = _current;
    final plannedInputs = workout.setInputs;
    final extraInputs = workout.extraSetInputs;

    if (workout.isBusy || state.isLogging(target)) return;
    final recalled = target is PlannedWorkoutSetInputTarget ? workout.recalledMetrics[target.setId] : null;
    final write = _logSetUseCase
        .execute(
          workout: workout.workout,
          exercises: workout.exercises,
          target: target,
          plannedInputs: plannedInputs,
          extraInputs: extraInputs,
          currentExerciseIndex: workout.exerciseIndex,
          currentSetIndex: workout.setIndex,
          currentWeightKg: workout.weightKg,
          currentRepetitions: workout.repetitions,
          recalledWeight: recalled?.weightKg,
          recalledDuration: recalled?.durationSec,
          recalledDistance: recalled?.distanceM,
          elapsedSeconds: workout.seconds,
          isCurrentSetRunning: workout.phase == WorkoutPhase.set,
        )
        .doOn(
          success: (executionId) {
            if (isClosed) return;
            if (target is ExtraWorkoutSetInputTarget) {
              final input = extraInputs[target.exerciseId]!.firstWhere((input) => input.id == target.setId);
              emit(
                _presentation.copyWith(
                  postedExtras: List.unmodifiable([
                    ..._presentation.postedExtras,
                    WorkoutSetExecution(
                      id: executionId,
                      plannedSetId: null,
                      outcome: WorkoutSetOutcome.performed,
                      kind: 'working',
                      weightKg: input.weight,
                      repetitions: input.repetitions,
                    ),
                  ]),
                ),
              );
            }
            _workout.onSetRecorded(target, plannedInputs: plannedInputs, extraInputs: extraInputs);
          },
          fail: (failure) {
            if (!isClosed) _workout.showSetFailure(failure.displayableError());
          },
        )
        .observeStatusChanges((status) {
          if (isClosed) return;
          emit(
            _presentation.copyWith(
              logResults: Map.unmodifiable({..._presentation.logResults, target.statusKey: status}),
            ),
          );
        });
    await _workout.trackSetWrite(write.then<void>((_) {}));
  }
}
