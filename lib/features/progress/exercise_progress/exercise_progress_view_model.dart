import 'dart:async';

import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/use_cases/list_exercise_progress_sets_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_history_context_use_case.dart';
import 'package:fitai/features/progress/domain/use_cases/load_exercise_progress_use_case.dart';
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
    this._loadHistoryContextUseCase,
  ) : _exerciseId = params.exerciseId;
  final LoadExerciseHistoryContextUseCase _loadHistoryContextUseCase;
  final String _exerciseId;
  final ExerciseProgressNavigator _navigator;
  final LoadExerciseProgressUseCase _loadExerciseProgressUseCase;
  final ListExerciseProgressSetsUseCase _listExerciseProgressSetsUseCase;
  int _generation = 0;
  int _detailsVersion = 0;
  ProgressCursor? _cursor;
  bool _retryFirstPage = true;
  ExerciseProgressPresentationViewState get _current => state as ExerciseProgressPresentationViewState;

  @override
  void onInit() => refresh();

  Future<void> refresh() async {
    _generation++;
    await Future.wait([loadDetails(), _loadSets(replace: true)]);
  }

  Future<void> loadDetails() async {
    if (_exerciseId.isEmpty) {
      emit(_current.copyWith(detailsError: true, detailsStatus: const FutureResult.success(null)));
      return;
    }
    final generation = _generation;
    final version = ++_detailsVersion;
    bool valid() => safeCall(_generation) == generation && version == _detailsVersion;
    emit(_current.copyWith(detailsError: false));
    try {
      await _loadExerciseProgressUseCase
          .execute(_exerciseId, ProgressPeriod.allTime)
          .doOn(
            success: (data) {
              if (valid()) emit(_current.copyWith(details: data));
            },
            fail: (failure) {
              if (valid() && failure.error.type != ApiErrorType.cancelled) emit(_current.copyWith(detailsError: true));
            },
          )
          .observeStatusChanges((status) {
            if (valid()) emit(_current.copyWith(detailsStatus: status.statusOnly));
          });
    } catch (_) {
      if (valid()) emit(_current.copyWith(detailsError: true));
    }
  }

  Future<void> _loadHistoryContext(List<ProgressSet> added, int generation) async {
    if (added.isEmpty) return;
    try {
      await _loadHistoryContextUseCase
          .execute(_exerciseId, added)
          .doOn(
            success: (context) {
              if (safeCall(_generation) != generation) return;
              safeEmit(
                _current.copyWith(
                  skippedByWorkout: Map.unmodifiable({...state.skippedByWorkout, ...context.skippedByWorkout}),
                  muscleLabel: state.muscleLabel.isEmpty ? context.muscles.take(2).join(' · ') : null,
                ),
              );
            },
            fail: (_) {}, // Optional metadata must not hide a successful page.
          );
    } catch (_) {
      // The set list remains usable without the history.
    }
  }

  Future<void> loadSets() async {
    if (!state.setsStatus.isPending) await _loadSets(replace: _retryFirstPage);
  }

  Future<void> _loadSets({required bool replace}) async {
    if (_exerciseId.isEmpty) {
      emit(_current.copyWith(setsError: true, setsStatus: const FutureResult.success(null)));
      return;
    }
    final generation = _generation;
    final cursor = replace ? null : _cursor;
    if (!replace && cursor == null) return;
    bool valid() => safeCall(_generation) == generation;
    _retryFirstPage = replace;
    emit(_current.copyWith(setsError: false));
    try {
      await _listExerciseProgressSetsUseCase
          .execute(_exerciseId, ProgressPeriod.allTime, cursor: cursor, previous: state.sets)
          .doOn(
            success: (page) {
              if (valid()) _applySetPage(page, replace: replace);
            },
            fail: (failure) {
              if (valid() && failure.error.type != ApiErrorType.cancelled) emit(_current.copyWith(setsError: true));
            },
          )
          .observeStatusChanges((status) {
            if (valid()) emit(_current.copyWith(setsStatus: status.statusOnly));
          });
    } catch (_) {
      if (valid()) emit(_current.copyWith(setsError: true));
    }
  }

  void _applySetPage(ExerciseProgressSetsPage page, {required bool replace}) {
    _cursor = page.next;
    _retryFirstPage = false;
    emit(
      _current.copyWith(
        sets: page.sets,
        hasMore: _cursor != null,
        skippedByWorkout: replace ? const {} : null,
      ),
    );
    unawaited(_loadHistoryContext(page.added, _generation));
  }

  Future<void> loadMore() async {
    if (state.hasMore && !state.setsError && !state.setsStatus.isPending) await _loadSets(replace: false);
  }

  void navigateBack() => _navigator.close();
}
