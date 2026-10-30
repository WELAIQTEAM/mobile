import 'package:dartz/dartz.dart';
import 'package:fitai/features/workouts/domain/model/completion_preview.dart';
import 'package:fitai/features/workouts/domain/model/failures/get_workout_completion_preview_failure.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class GetWorkoutCompletionPreviewUseCase {
  const GetWorkoutCompletionPreviewUseCase(this._repository);

  final WorkoutRepository _repository;

  Future<Either<GetWorkoutCompletionPreviewFailure, CompletionPreview>>
  execute({
    required String workoutId,
  }) => _repository.completionPreview(workoutId: workoutId);
}
