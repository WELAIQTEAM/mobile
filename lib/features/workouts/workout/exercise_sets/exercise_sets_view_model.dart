import 'package:fitai/core/core.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_input_target.dart';
import 'package:fitai/features/workouts/domain/use_cases/add_extra_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/change_workout_set_input_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/log_workout_set_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/recall_workout_set_use_case.dart';
import 'package:fitai/features/workouts/presentation/log_workout_set_failure_displayable_error.dart';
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
    this._recallSetUseCase,
  );

  final WorkoutViewModel _workout;
  final LogWorkoutSetUseCase _logSetUseCase;
  final AddExtraWorkoutSetUseCase _addExtraSetUseCase;
  final ChangeWorkoutSetInputUseCase _changeSetInputUseCase;
  final RecallWorkoutSetUseCase _recallSetUseCase;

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
        identical(previous.drafts, next.drafts) &&
        previous.exerciseIndex == next.exerciseIndex &&
        previous.setNumber == next.setNumber &&
        previous.phase == next.phase &&
        previous.showsRecordedSet == next.showsRecordedSet &&
        previous.isBusy == next.isBusy) {
      return;
    }
    if (!identical(previous.workout, next.workout)) {
      final ids = {
        for (final execution in next.workout?.executions ?? const <WorkoutExerciseExecution>[])
          if (execution.plannedExerciseId == exerciseId)
            for (final set in execution.sets) set.id,
      };
      final results = {..._presentation.logResults}
        ..removeWhere(
          (_, status) => ids.contains(status.result?.getSuccess()?.id),
        );
      safeEmit(
        _presentation.copyWith(
          workout: next,
          logResults: Map.unmodifiable(results),
        ),
      );
    } else {
      safeEmit(_presentation.copyWith(workout: next));
    }
  }

  Future<void> logSet(int index) async {
    final selectedIndex = exerciseIndex;
    if (selectedIndex < 0) return;
    final exercise = _current.exercises[selectedIndex].planned;
    final sets = exercise.sessionSets;
    if (index < 0 || index >= sets.length) return;
    if (state.postedExecution(exercise.id, sets[index].id) == null) {
      await _log(PlannedWorkoutSetInputTarget(exercise.id, sets[index].id));
    }
  }

  Future<void> logExtra(int id) => _log(ExtraWorkoutSetInputTarget(exerciseId, id));

  Future<void> removeSet(String executionId, {String? plannedSetId}) async {
    final removed = await _workout.removeSetExecution(executionId, plannedSetId: plannedSetId);
    if (!removed) return;
    final results = {..._presentation.logResults}
      ..removeWhere((_, status) => status.result?.getSuccess()?.id == executionId);
    safeEmit(_presentation.copyWith(logResults: Map.unmodifiable(results)));
  }

  void addSet() {
    if (_current.isBusy) return;
    final inputs = _addExtraSetUseCase.execute(
      workout: _current.workout,
      exercises: _current.exercises,
      exerciseIndex: exerciseIndex,
      currentExerciseIndex: _current.exerciseIndex,
      currentSetIndex: _current.setIndex,
      drafts: _current.drafts,
    );
    _workout.updateDrafts(inputs);
  }

  void recallSet(WorkoutHistorySet value) {
    final workout = _current;
    final recall = _recallSetUseCase.execute(
      workout: workout.workout,
      exerciseId: exerciseId,
      currentExercise: workout.exercises.elementAtOrNull(workout.exerciseIndex)?.planned,
      currentSetIndex: workout.setIndex,
      source: value,
    );
    if (recall == null || !state.acceptsRecall(workout, recall.target)) return;
    _workout.applyHistorySet(recall.target.setId, recall.draft);
  }

  void changeSetInput(WorkoutSetInputTarget target, {num? weight, int? repetitions}) {
    if (_current.isBusy || state.isLogging(target)) return;
    final result = _changeSetInputUseCase.execute(
      target: target,
      exercises: _current.exercises,
      drafts: _current.drafts,
      weight: weight,
      repetitions: repetitions,
    );
    _workout.updateDrafts(result);
  }

  Future<void> _log(WorkoutSetInputTarget target) async {
    final workout = _current;
    if (workout.isBusy || state.isLogging(target)) return;
    final draft = workout.drafts[target];
    final write = _logSetUseCase
        .execute(
          workout: workout.workout,
          target: target,
          draft: draft,
          elapsedSeconds: workout.isRunning(target) ? workout.seconds : null,
        )
        .doOn(
          success: (_) => safeCall(_workout)?.onSetRecorded(target, draft),
          fail: (failure) => safeCall(_workout)?.showSetFailure(failure.displayableError()),
        )
        .observeStatusChanges((status) {
          safeEmit(
            _presentation.copyWith(
              logResults: Map.unmodifiable({..._presentation.logResults, target.statusKey: status}),
            ),
          );
        });
    await _workout.trackSetWrite(write);
  }
}
