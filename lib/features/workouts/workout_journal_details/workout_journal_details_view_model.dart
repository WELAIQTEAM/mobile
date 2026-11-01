import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/workouts/domain/repositories/exercise_repository.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';
import 'package:fitai/features/workouts/workout_journal_details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/workouts/workout_journal_details/workout_journal_details_navigator.dart';
import 'package:fitai/features/workouts/workout_journal_details/workout_journal_details_presentation_view_state.dart';

class WorkoutJournalDetailsViewModel extends AppCubit<WorkoutJournalDetailsViewState> {
  WorkoutJournalDetailsViewModel(
    super.initialState,
    this._params,
    this._navigator,
    this._getWorkout,
    this._exercises,
  );

  final WorkoutJournalDetailsInitialParams _params;
  final WorkoutJournalDetailsNavigator _navigator;
  final GetWorkoutByIdUseCase _getWorkout;
  final ExerciseRepository _exercises;

  WorkoutJournalDetailsPresentationViewState get _current => state as WorkoutJournalDetailsPresentationViewState;

  @override
  void onInit() => load();

  Future<void> load() async {
    emit(_current.copyWith(isLoading: true, hasError: false));
    if (_params.workoutId.isEmpty) {
      emit(_current.copyWith(isLoading: false, hasError: true));
      return;
    }
    final result = await _getWorkout.execute(_params.workoutId);
    if (isClosed) return;
    final workout = result.getSuccess();
    if (workout == null) {
      emit(_current.copyWith(isLoading: false, hasError: true));
      return;
    }
    final ids = workout.executions.map((item) => item.actualExerciseId).whereType<String>().toSet();
    final names = <String, String>{};
    for (final id in ids) {
      final exercise = (await _exercises.getById(id)).getSuccess();
      if (isClosed) return;
      if (exercise != null) names[id] = exercise.name;
    }
    emit(_current.copyWith(workout: workout, exerciseNames: Map.unmodifiable(names), isLoading: false));
  }

  void navigateBack() => _navigator.close();
}
