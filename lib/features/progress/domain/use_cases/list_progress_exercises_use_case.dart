import 'package:dartz/dartz.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/progress/domain/model/failures/list_progress_exercises_failure.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/repositories/progress_read_store.dart';

typedef ProgressExerciseList = ({List<ExerciseProgress> items, ProgressCursor? next});

class ListProgressExercisesUseCase {
  const ListProgressExercisesUseCase(this._store);
  final ProgressReadStore _store;

  Future<Either<ListProgressExercisesFailure, ProgressExerciseList>> execute(
    ProgressPeriod period, {
    ProgressExerciseList? resume,
    required bool Function() isCurrent,
    required void Function(ProgressExerciseList) onPage,
  }) async {
    final items = {for (final item in resume?.items ?? const <ExerciseProgress>[]) item.id: item};
    var cursor = resume?.next;
    while (isCurrent() && !_store.closed) {
      final result = await _store.readExercises(period, cursor: cursor?.value, policy: ProgressReadPolicy.preferCache);
      if (!isCurrent() || _store.closed) break;
      final failure = result.getFailure();
      if (failure != null) return left(failure);

      final page = result.getSuccess()!;
      for (final item in page.items) {
        items[item.id] = item;
      }
      cursor = ProgressCursor.next(cursor, page.nextCursor);
      final batch = (items: List<ExerciseProgress>.unmodifiable(items.values), next: cursor);
      if (cursor == null) return right(batch);
      onPage(batch);
    }
    return left(const ListProgressExercisesFailure.unknown(ApiError(type: ApiErrorType.cancelled)));
  }
}
