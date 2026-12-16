import 'dart:async';

import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_initial_params.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_navigator.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_presentation_view_state.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/repositories/progress_read_store.dart';
import 'package:fitai/features/progress/domain/use_cases/list_progress_exercises_use_case.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/presentation/progress_failure_displayable_error.dart';

class AllExercisesViewModel extends AppCubit<AllExercisesViewState> with SubscriptionsMixin<AllExercisesViewState> {
  AllExercisesViewModel(super.initialState, this._params, this._navigator, this._reads, this._listExercisesUseCase);
  final AllExercisesInitialParams _params;
  final AllExercisesNavigator _navigator;
  final ProgressReadStore _reads;
  final ListProgressExercisesUseCase _listExercisesUseCase;
  AllExercisesPresentationViewState get _current => state as AllExercisesPresentationViewState;
  ProgressExerciseList? _resume;
  int _generation = 0;
  bool _busy = false;

  @override
  void onInit() {
    this <<
        _reads.invalidations.listen(
          (_) {
            _generation++;
            _busy = false;
            _resume = null;
            unawaited(load());
          },
          onDone: () {
            _resume = null;
            safeEmit(const AllExercisesPresentationViewState(recordExerciseIds: {}));
          },
        );
    unawaited(load());
  }

  Future<void> load() async {
    if (_busy || _reads.closed) return;
    _busy = true;
    final generation = _generation;
    bool current() => safeCall(_generation) == generation && !_reads.closed;
    void display(ProgressExerciseList page) {
      if (!current()) return;
      _resume = page.next == null ? null : page;
      safeEmit(_current.copyWith(items: page.items, failed: false, loaded: page.next == null));
    }

    try {
      await _listExercisesUseCase
          .execute(_params.period, resume: _resume, isCurrent: current, onPage: display)
          .doOn(
            success: display,
            fail: (failure) {
              if (!current()) return;
              final error = failure.displayableError();
              if (error.cancelled) return;
              safeEmit(_current.copyWith(failed: true, loaded: false));
              safeCall(_navigator)?.showError(error);
            },
          );
    } finally {
      if (current()) _busy = false;
    }
  }

  void selectSort(ExerciseSort sort) {
    if (sort != state.sort) safeEmit(_current.copyWith(sort: sort));
  }

  void openExercise(ExerciseProgress e) =>
      _navigator.openExercise(ExerciseProgressInitialParams(exerciseId: e.id, exerciseName: e.name));
  void closePage() => _navigator.close();
}
