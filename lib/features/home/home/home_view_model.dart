import 'dart:async';

import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/home/domain/use_cases/create_workout_use_case.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/features/home/home/home_navigator.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/presentation/home_failure_displayable_error.dart';
import 'package:fitai/features/workouts/domain/use_cases/get_workout_by_id_use_case.dart';

class HomeViewModel extends AppCubit<HomeViewState> {
  HomeViewModel(
    super.initialState,
    this._navigator,
    this._loadHome,
    this._create,
    this._getWorkout,
  );

  final HomeNavigator _navigator;
  final LoadHomeUseCase _loadHome;
  final CreateWorkoutUseCase _create;
  final GetWorkoutByIdUseCase _getWorkout;
  int _loadGeneration = 0;

  HomePresentationViewState get _current => state as HomePresentationViewState;

  @override
  void onInit() => load();

  Future<void> load() async {
    final generation = ++_loadGeneration;
    emit(_current.copyWith(details: {}));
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
    if (!isClosed && generation == _loadGeneration && !_current.canRetryLoad) {
      await _loadSelectedDetails();
    }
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
            if (!isClosed) _navigator.showError(failure.displayableError());
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(createResult: result));
        });
  }

  void openCompletedWorkout(String id) => _navigator.openCompletedWorkout(id);

  void openWorkout(String id) => _navigator.openWorkout(id);

  void selectDate(DateTime date) {
    emit(_current.copyWith(selectedDate: date));
    unawaited(_loadSelectedDetails());
  }

  Future<void> _loadSelectedDetails() async {
    final ids = _current.selectedWorkouts.map((workout) => workout.id).where((id) => !_current.details.containsKey(id));
    await Future.wait(ids.toList().map(loadWorkoutDetails));
  }

  Future<void> loadWorkoutDetails(String id) async {
    final generation = _loadGeneration;
    emit(_current.copyWith(details: {..._current.details, id: const FutureResult.pending()}));
    try {
      final result = await _getWorkout.execute(id);
      if (!isClosed && generation == _loadGeneration) {
        emit(_current.copyWith(details: {..._current.details, id: FutureResult.success(result)}));
      }
    } catch (_) {
      if (!isClosed && generation == _loadGeneration) {
        emit(_current.copyWith(details: {..._current.details, id: const FutureResult.rejected(null)}));
      }
    }
  }
}

