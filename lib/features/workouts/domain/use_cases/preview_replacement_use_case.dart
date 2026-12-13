import 'package:fitai/features/workouts/domain/model/failures/preview_replacement_failure.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class PreviewReplacementUseCase {
  const PreviewReplacementUseCase(this._repository);
  final WorkoutRepository _repository;
  Future<Either<PreviewReplacementFailure, PlannedExercise>> execute({
    required String templateId,
    required String rowId,
    required String exerciseId,
  }) => _repository.previewReplacement(templateId: templateId, rowId: rowId, exerciseId: exerciseId);
}
