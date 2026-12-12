import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_initial_params.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_navigator.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_presentation_view_state.dart';
import 'package:fitai/features/progress/data/progress_reads.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';

class AllExercisesViewModel extends AppCubit<AllExercisesViewState> with SubscriptionsMixin<AllExercisesViewState> {
  AllExercisesViewModel(super.initialState, this._params, this._navigator, this._reads);
  final AllExercisesInitialParams _params;
  final AllExercisesNavigator _navigator;
  final ProgressReads _reads;
  AllExercisesPresentationViewState get _current => state as AllExercisesPresentationViewState;
  final _items = <String, ExerciseProgress>{};
  final _visited = <String>{};
  String? _cursor;
  int _generation = 0;
  bool _busy = false;
  @override
  void onInit() {
    this <<
        _reads.invalidations.listen((_) {
          _generation++;
          _busy = false;
          _cursor = null;
          _visited.clear();
          load();
        });
    load();
  }

  Future<void> load() async {
    if (_busy || _reads.closed) return;
    _busy = true;
    final generation = _generation;
    bool valid() => safeCall(_generation) == generation && !_reads.closed;
    void fail(ApiError error) {
      if (!valid()) return;
      emit(_current.copyWith(failed: error.type != ApiErrorType.cancelled));
      _navigator.showError(DisplayableError.fromCause(cause: error, message: 'Не удалось загрузить упражнения.'));
    }

    try {
      if (_cursor == null) {
        final read = _reads.firstPage(_params.period);
        if (read.data == null || read.failure != null) await read.read();
        if (!valid()) return;
        if (read.failure case final error?) {
          fail(error.error);
          return;
        }
        final first = read.data;
        if (first == null) return;
        _items.clear();
        _visited.clear();
        _add(first);
      }
      while (_cursor != null) {
        final cursor = _cursor!;
        final result = await _reads.loadPage(_params.period, cursor: cursor);
        if (!valid()) return;
        final page = result.fold<ProgressPageData<ExerciseProgress>?>((e) {
          fail(e.error);
          return null;
        }, (v) => v);
        if (page == null) return;
        _visited.add(cursor);
        _add(page);
      }
    } catch (_) {
      if (valid()) fail(const ApiError(type: ApiErrorType.unknown));
    } finally {
      if (valid()) _busy = false;
    }
  }

  void _add(ProgressPageData<ExerciseProgress> page) {
    for (final e in page.items) {
      _items[e.id] = e;
    }
    _cursor = _visited.contains(page.nextCursor) ? null : page.nextCursor;
    emit(_current.copyWith(items: _items.values, failed: false, loaded: _cursor == null));
  }

  void selectSort(ExerciseSort sort) {
    if (sort != state.sort) emit(_current.copyWith(sort: sort));
  }

  void openExercise(ExerciseProgress e) =>
      _navigator.openExercise(ExerciseProgressInitialParams(exerciseId: e.id, exerciseName: e.name));
  void closePage() => _navigator.close();
}
