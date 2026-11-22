import 'package:fitai/core/domain/model/api_error.dart';
import 'dart:async';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/load_progress_summary_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/list_progress_exercises_use_case.dart';
import 'package:fitai/features/progress/progress/progress_navigator.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';

class ProgressViewModel extends AppCubit<ProgressViewState> {
  ProgressViewModel(
    super.initialState,
    this._navigator,
    this._loadProgressSummaryUseCase,
    this._listProgressExercisesUseCase,
  );
  final ProgressNavigator _navigator;
  final LoadProgressSummaryUseCase _loadProgressSummaryUseCase;
  final ListProgressExercisesUseCase _listProgressExercisesUseCase;
  int _generation = 0;
  int _summaryVersion = 0;
  int _listVersion = 0;
  String? _cursor;
  ProgressPresentationViewState get _current => state as ProgressPresentationViewState;

  @override
  void onInit() => refresh();

  Future<void> refresh() async {
    _generation++;
    _cursor = null;
    emit(ProgressPresentationViewState(period: state.period, summary: state.summary));
    await Future.wait([loadSummary(), loadExercises()]);
  }

  void selectPeriod(ProgressPeriod period) {
    if (state.period == period) return;
    _generation++;
    _cursor = null;
    emit(ProgressPresentationViewState(period: period, summary: state.summary));
    unawaited(Future.wait([loadSummary(), loadExercises()]));
  }

  Future<void> loadSummary() async {
    final generation = _generation;
    final version = ++_summaryVersion;
    bool valid() => !isClosed && generation == _generation && version == _summaryVersion;
    emit(_current.copyWith(summaryError: false));
    try {
      await _loadProgressSummaryUseCase
          .execute(state.period)
          .doOn(
            success: (data) {
              if (valid()) emit(_current.copyWith(summary: data));
            },
            fail: (failure) {
              if (valid() && failure.error.type != ApiErrorType.cancelled) emit(_current.copyWith(summaryError: true));
            },
          )
          .observeStatusChanges((status) {
            if (valid()) emit(_current.copyWith(summaryStatus: status.mapResult<void>((_) => null)));
          });
    } catch (_) {
      if (valid()) emit(_current.copyWith(summaryError: true));
    }
  }

  Future<void> loadExercises() async {
    if (state.listStatus.isPending) return;
    final generation = _generation;
    final version = ++_listVersion;
    final cursor = _cursor;
    bool valid() => !isClosed && generation == _generation && version == _listVersion;
    emit(_current.copyWith(listError: false));
    try {
      await _listProgressExercisesUseCase
          .execute(state.period, cursor: cursor)
          .doOn(
            success: (page) {
              if (!valid()) return;
              final ids = state.exercises.map((item) => item.id).toSet();
              final items = [...state.exercises, ...page.items.where((item) => ids.add(item.id))];
              _cursor = page.nextCursor;
              emit(_current.copyWith(exercises: List.unmodifiable(items), hasMore: _cursor != null));
            },
            fail: (failure) {
              if (valid() && failure.error.type != ApiErrorType.cancelled) emit(_current.copyWith(listError: true));
            },
          )
          .observeStatusChanges((status) {
            if (valid()) emit(_current.copyWith(listStatus: status.mapResult<void>((_) => null)));
          });
    } catch (_) {
      if (valid()) emit(_current.copyWith(listError: true));
    }
  }

  void loadMore() {
    if (state.hasMore && !state.listError && !state.listStatus.isPending) unawaited(loadExercises());
  }

  void openExercise(String id, String name) =>
      _navigator.openExercise(ExerciseProgressInitialParams(exerciseId: id, exerciseName: name));
}
