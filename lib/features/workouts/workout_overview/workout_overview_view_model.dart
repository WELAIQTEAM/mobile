import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/use_cases/load_workout_overview_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/open_exercise_video_use_case.dart';
import 'package:fitai/features/workouts/domain/use_cases/start_workout_use_case.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_navigator.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_presentation_view_state.dart';
import 'package:fitai/features/workouts/presentation/workout_failure_displayable_error.dart';

class WorkoutOverviewViewModel extends AppCubit<WorkoutOverviewViewState> {
  WorkoutOverviewViewModel(
    super.initialState,
    this._params,
    this._navigator,
    this._loadOverview,
    this._startWorkout,
    this._openVideo,
  );

  final WorkoutOverviewInitialParams _params;
  final WorkoutOverviewNavigator _navigator;
  final LoadWorkoutOverviewUseCase _loadOverview;
  final StartWorkoutUseCase _startWorkout;
  final OpenExerciseVideoUseCase _openVideo;

  WorkoutOverviewPresentationViewState get _current =>
      state as WorkoutOverviewPresentationViewState;

  @override
  void onInit() => load();

  Future<void> load() async {
    await _loadOverview
        .execute(_params.workoutId)
        .doOn(
          fail: (failure) {
            if (!isClosed) _navigator.showError(failure.displayableError());
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(loadResult: result));
        });
  }

  void showExercise(WorkoutExercise exercise) =>
      emit(_current.copyWith(selectedExercise: exercise));

  void closeExercise() => emit(_current.copyWith(clearSelection: true));

  Future<void> openExerciseVideo() async {
    final url = _current.selectedExercise?.exercise.videoUrl;
    if (url == null || _current.isOpeningVideo) return;
    await _openVideo
        .execute(url)
        .doOn(
          fail: (failure) {
            if (!isClosed) _navigator.showError(failure.displayableError());
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(videoResult: result));
        });
  }

  Future<void> start() async {
    final workout = _current.workout;
    if (workout == null || _current.isStarting) {
      return;
    }
    await _startWorkout
        .execute(workout)
        .doOn(
          success: (startedWorkout) {
            if (!isClosed) {
              _navigator.openWorkout(
                startedWorkout.id,
                startedWorkout.title,
                _current.exercises,
              );
            }
          },
          fail: (failure) {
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
      _navigator.openWorkout(workout.id, workout.title, _current.exercises);
    }
  }

  void navigateBack() => _navigator.close();
}
