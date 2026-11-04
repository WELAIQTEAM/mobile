import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/watch_sync/watch_sync.g.dart';
import 'package:fitai/features/home/domain/use_cases/create_workout_use_case.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/features/home/home/home_navigator.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/presentation/home_failure_displayable_error.dart';
import 'package:flutter/services.dart';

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

  HomePresentationViewState get _current => state as HomePresentationViewState;

  @override
  void onInit() => load();

  Future<void> load() async {
    await _loadHome
        .execute()
        .doOn(
          fail: (failure) {
            if (!isClosed) _navigator.showError(failure.displayableError());
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(loadResult: result));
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
            if (!isClosed) _navigator.showError(failure.displayableError());
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(createResult: result));
        });
  }

  void openCompletedWorkout(String id) => _navigator.openCompletedWorkout(id);

  void openWorkout(String id) => _navigator.openWorkout(id);

  Future<bool> sendToWear() async {
    try {
      await WatchSyncHostApi().sendMessage('Hello world');
      return true;
    } on PlatformException catch (error) {
      if (!isClosed) {
        _navigator.showError(
          DisplayableError(
            message: switch (error.code) {
              'no_wear_device' => 'Не найдены подключённые часы с приложением FitAI.',
              'send_failed' => 'Не удалось отправить сообщение на все часы.',
              _ => 'Не удалось отправить сообщение на часы.',
            },
          ),
        );
      }
      return false;
    }
  }
}
