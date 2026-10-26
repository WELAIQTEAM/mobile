import 'dart:async';

import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/features/workouts/workout/workout_navigator.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';

class WorkoutViewModel extends AppCubit<WorkoutViewState> {
  WorkoutViewModel(super.initialState, this._navigator);

  final WorkoutNavigator _navigator;
  Timer? _ticker;

  WorkoutPresentationViewState get _current =>
      state as WorkoutPresentationViewState;

  @override
  void onInit() {
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (isClosed) return;
    if (_current.phase == WorkoutPhase.rest) {
      if (_current.seconds <= 1) {
        startNextSet();
      } else {
        emit(_current.copyWith(seconds: _current.seconds - 1));
      }
    } else {
      final seconds = _current.seconds + 1;
      emit(
        _current.copyWith(
          seconds: seconds,
          isCollapsed: seconds >= 60 ? false : null,
        ),
      );
    }
  }

  void changeWeight(int delta) => emit(
    _current.copyWith(
      weightKg: (_current.weightKg + delta).clamp(0, 500).toInt(),
    ),
  );

  void changeRepetitions(int delta) => emit(
    _current.copyWith(
      repetitions: (_current.repetitions + delta).clamp(0, 100).toInt(),
    ),
  );

  void collapseSheet() => emit(_current.copyWith(isCollapsed: true));

  void expandSheet() => emit(_current.copyWith(isCollapsed: false));

  void logSet() {
    if (_current.phase != WorkoutPhase.set) return;
    emit(
      _current.copyWith(
        phase: WorkoutPhase.rest,
        seconds: 72,
        isCollapsed: false,
      ),
    );
  }

  void editLoggedSet() =>
      emit(_current.copyWith(phase: WorkoutPhase.set, seconds: 23));

  void undoLoggedSet() => editLoggedSet();

  void addRestTime() => emit(_current.copyWith(seconds: _current.seconds + 30));

  void startNextSet() {
    if (_current.isLastSet) {
      finishExercise();
      return;
    }
    emit(
      _current.copyWith(
        setIndex: _current.setIndex + 1,
        seconds: 0,
        phase: WorkoutPhase.set,
        isCollapsed: false,
      ),
    );
  }

  void finishExercise() {
    final nextIndex = _current.exerciseIndex + 1;
    if (nextIndex >= _current.params.exercises.length) {
      _navigator.closeWorkout();
      return;
    }
    final sets = _current.params.exercises[nextIndex].planned.workingSets;
    final nextSet = sets.isEmpty ? null : sets.first;
    emit(
      _current.copyWith(
        exerciseIndex: nextIndex,
        setIndex: 0,
        seconds: 0,
        weightKg: nextSet?.targetWeightKg?.round() ?? 80,
        repetitions: nextSet?.minReps ?? 7,
        phase: WorkoutPhase.set,
        isCollapsed: false,
      ),
    );
  }

  void navigateBack() => _navigator.closeWorkout();

  @override
  Future<void> close() async {
    _ticker?.cancel();
    await super.close();
  }
}
