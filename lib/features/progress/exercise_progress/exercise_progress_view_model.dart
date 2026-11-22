import 'package:fitai/core/domain/model/api_error.dart';
import 'dart:async';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/list_exercise_progress_sets_use_case.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_navigator.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_presentation_view_state.dart';

class ExerciseProgressViewModel extends AppCubit<ExerciseProgressViewState> {
  ExerciseProgressViewModel(
    super.initialState,
    ExerciseProgressInitialParams params,
    this._navigator,
    this._loadExerciseProgressUseCase,
    this._listExerciseProgressSetsUseCase,
  ) : _exerciseId = params.exerciseId;
  final String _exerciseId;
  final ExerciseProgressNavigator _navigator;
  final LoadExerciseProgressUseCase _loadExerciseProgressUseCase;
  final ListExerciseProgressSetsUseCase _listExerciseProgressSetsUseCase;
  int _generation = 0;
  int _detailsVersion = 0;
  int _setsVersion = 0;
  String? _cursor;
  ExerciseProgressPresentationViewState get _current => state as ExerciseProgressPresentationViewState;

  @override
  void onInit() => refresh();
  Future<void> refresh() async {
    _generation++;
    _cursor = null;
    emit(
      ExerciseProgressPresentationViewState(
        exerciseName: state.exerciseName,
        period: state.period,
        details: state.details,
      ),
    );
    await Future.wait([loadDetails(), loadSets()]);
  }

  void selectPeriod(ProgressPeriod period) {
    if (state.period == period) return;
    _generation++;
    _cursor = null;
    emit(
      ExerciseProgressPresentationViewState(exerciseName: state.exerciseName, period: period, details: state.details),
    );
    unawaited(Future.wait([loadDetails(), loadSets()]));
  }

  Future<void> loadDetails() async {
    if (_exerciseId.isEmpty) {
      emit(_current.copyWith(detailsError: true, detailsStatus: const FutureResult.success(null)));
      return;
    }
    final generation = _generation;
    final version = ++_detailsVersion;
    bool valid() => !isClosed && generation == _generation && version == _detailsVersion;
    emit(_current.copyWith(detailsError: false));
    try {
      await _loadExerciseProgressUseCase
          .execute(_exerciseId, state.period)
          .doOn(
            success: (data) {
              if (valid()) emit(_current.copyWith(details: data));
            },
            fail: (failure) {
              if (valid() && failure.error.type != ApiErrorType.cancelled) emit(_current.copyWith(detailsError: true));
            },
          )
          .observeStatusChanges((status) {
            if (valid()) emit(_current.copyWith(detailsStatus: status.mapResult<void>((_) => null)));
          });
    } catch (_) {
      if (valid()) emit(_current.copyWith(detailsError: true));
    }
  }

  Future<void> loadSets() async {
    if (_exerciseId.isEmpty) {
      emit(_current.copyWith(setsError: true, setsStatus: const FutureResult.success(null)));
      return;
    }
    if (state.setsStatus.isPending) return;
    final generation = _generation;
    final version = ++_setsVersion;
    final cursor = _cursor;
    bool valid() => !isClosed && generation == _generation && version == _setsVersion;
    emit(_current.copyWith(setsError: false));
    try {
      await _listExerciseProgressSetsUseCase
          .execute(_exerciseId, state.period, cursor: cursor)
          .doOn(
            success: (page) {
              if (!valid()) return;
              final ids = state.sets.map((item) => item.id).toSet();
              final items = [...state.sets, ...page.items.where((item) => ids.add(item.id))];
              _cursor = page.nextCursor;
              emit(_current.copyWith(sets: List.unmodifiable(items), hasMore: _cursor != null));
            },
            fail: (failure) {
              if (valid() && failure.error.type != ApiErrorType.cancelled) emit(_current.copyWith(setsError: true));
            },
          )
          .observeStatusChanges((status) {
            if (valid()) emit(_current.copyWith(setsStatus: status.mapResult<void>((_) => null)));
          });
    } catch (_) {
      if (valid()) emit(_current.copyWith(setsError: true));
    }
  }

  void loadMore() {
    if (state.hasMore && !state.setsError && !state.setsStatus.isPending) unawaited(loadSets());
  }

  void navigateBack() => _navigator.close();
}
