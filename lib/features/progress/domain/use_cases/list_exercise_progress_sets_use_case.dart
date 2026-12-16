import 'package:dartz/dartz.dart';
import 'package:fitai/features/progress/domain/model/failures/list_exercise_progress_sets_failure.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/domain/repositories/progress_repository.dart';

typedef ExerciseProgressSetsPage = ({List<ProgressSet> sets, List<ProgressSet> added, ProgressCursor? next});

class ListExerciseProgressSetsUseCase {
  const ListExerciseProgressSetsUseCase(this._repository);
  final ProgressRepository _repository;

  Future<Either<ListExerciseProgressSetsFailure, ExerciseProgressSetsPage>> execute(
    String exerciseId,
    ProgressPeriod period, {
    ProgressCursor? cursor,
    List<ProgressSet> previous = const [],
  }) async {
    final result = await _repository.sets(exerciseId, period, cursor: cursor?.value);
    return result.map((page) {
      final existing = cursor == null ? const <ProgressSet>[] : previous;
      final ids = existing.map((s) => s.id).toSet();
      final added = List<ProgressSet>.unmodifiable(page.items.where((s) => ids.add(s.id)));
      return (
        sets: existing.isEmpty ? added : List<ProgressSet>.unmodifiable([...existing, ...added]),
        added: added,
        next: ProgressCursor.next(cursor, page.nextCursor),
      );
    });
  }
}
