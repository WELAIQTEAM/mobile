import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/home/presentation/create_workout_failure_displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/domain/use_cases/create_workout_use_case.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/features/home/home/home_navigator.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/presentation/home_failure_displayable_error.dart';

class HomeViewModel extends AppCubit<HomeViewState> {
  HomeViewModel(
    super.initialState,
    this._navigator,
    this._loadHome,
    this._create,
  );

  final HomeNavigator _navigator;
  final LoadHomeUseCase _loadHome;
  final CreateWorkoutUseCase _create;
  int _loadGeneration = 0;

  HomePresentationViewState get _current => state as HomePresentationViewState;

  @override
  void onInit() => load();

  Future<void> load() async {
    final generation = ++_loadGeneration;
    await _loadHome
        .execute()
        .doOn(
          fail: (failure) {
            if (!isClosed && generation == _loadGeneration) _navigator.showError(failure.displayableError());
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed && generation == _loadGeneration) emit(_current.copyWith(loadResult: result));
        });
  }

  Future<void> createWorkout() async {
    if (_current.isCreating) return;
    await _create
        .execute()
        .doOn(
          success: (workout) {
            if (!isClosed) _navigator.openWorkout(workout.id);
          },
          fail: (failure) {
            if (!isClosed && failure.error.type != ApiErrorType.cancelled) {
              _navigator.showError(failure.displayableError());
            }
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(createResult: result));
        });
  }

  void openCompletedWorkout(String id) => _navigator.openCompletedWorkout(id);

  void openWorkout(String id) => _navigator.openWorkout(id);

  Future<void> showAllWorkouts() async {
    final workout = await _navigator.chooseWorkout(state.workouts);
    if (isClosed || workout == null) return;
    if (workout.status == 'finished') {
      openCompletedWorkout(workout.id);
    } else {
      openWorkout(workout.id);
    }
  }

  void selectDate(DateTime date) => emit(_current.copyWith(selectedDate: date));
}
