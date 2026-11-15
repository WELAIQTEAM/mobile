import 'dart:async';

import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/watch_sync/watch_sync.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_overview_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/start_workout_use_case.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_navigator.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_presentation_view_state.dart';
import 'package:fitai/features/workouts/presentation/workout_failure_displayable_error.dart';
import 'package:fitai/features/workouts/presentation/exercise_video_warmup.dart';

class WorkoutOverviewViewModel extends AppCubit<WorkoutOverviewViewState> {
  WorkoutOverviewViewModel(
    super.initialState,
    this._params,
    this._navigator,
    this._loadOverview,
    this._startWorkout,
    this._watchSync,
    this._videoWarmup,
  );

  final WorkoutOverviewInitialParams _params;
  final WorkoutOverviewNavigator _navigator;
  final LoadWorkoutOverviewUseCase _loadOverview;
  final StartWorkoutUseCase _startWorkout;
  final WatchSync _watchSync;
  final ExerciseVideoWarmup _videoWarmup;
  bool _handingOffVideos = false;

  WorkoutOverviewPresentationViewState get _current => state as WorkoutOverviewPresentationViewState;

  @override
  void onInit() => load();

  Future<void> load() async {
    await _loadOverview
        .execute(_params.workoutId)
        .doOn(
          success: (content) {
            if (!isClosed) _warmVideos(content.exercises);
          },
          fail: (failure) {
            if (!isClosed) _navigator.showError(failure.displayableError());
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(loadResult: result));
        });
  }

  Future<void> reorderExercises() async {
    final workout = _current.workout;
    if (workout == null) return;
    final updated = await _navigator.reorder(workout, _current.exercises);
    if (updated == null || isClosed) return;
    _loadOverview.contentFor(updated).fold(
      (failure) => _navigator.showError(failure.displayableError()),
      (content) {
        _warmVideos(content.exercises);
        emit(_current.copyWith(loadResult: FutureResult.success(success(content)), clearStartResult: true));
      },
    );
  }

  void showExercise(WorkoutExercise exercise) => emit(_current.copyWith(selectedExercise: exercise));

  void closeExercise() => emit(_current.copyWith(clearSelection: true));

  Future<void> start() async {
    final workout = _current.workout;
    if (workout == null || _current.isStarting) {
      return;
    }
    _warmVideos(_current.exercises);
    await _startWorkout
        .execute(workout)
        .doOn(
          success: (startedWorkout) {
            if (!isClosed) {
              _loadOverview.contentFor(startedWorkout).fold(
                (failure) {
                  _videoWarmup.clear();
                  _navigator.showError(failure.displayableError());
                },
                (content) {
                  _handingOffVideos = true;
                  unawaited(_openWorkout(startedWorkout.id, startedWorkout.title, content.exercises));
                },
              );
            }
          },
          fail: (failure) {
            _videoWarmup.clear();
            if (!isClosed) _navigator.showError(failure.displayableError());
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(startResult: result));
        });
  }

  void openActiveWorkout() {
    final workout = _current.workout;
    if (workout != null) {
      _warmVideos(_current.exercises);
      unawaited(_watchSync.startWorkout(workout));
      _handingOffVideos = true;
      unawaited(_openWorkout(workout.id, workout.title, _current.exercises));
    }
  }

  Future<void> _openWorkout(String id, String title, List<WorkoutExercise> exercises) async {
    await _navigator.openWorkout(id, title, exercises);
    if (isClosed) return;
    _handingOffVideos = false;
    emit(_current.copyWith(clearStartResult: true));
    await load();
  }

  void _warmVideos(List<WorkoutExercise> exercises) {
    _videoWarmup.warm(exercises.take(2).map((item) => item.exercise.videoUrl).toList());
  }

  void navigateBack() {
    _videoWarmup.clear();
    _navigator.close();
  }

  @override
  FutureOr<void> onClose() {
    if (!_handingOffVideos) _videoWarmup.clear();
    return super.onClose();
  }
}
