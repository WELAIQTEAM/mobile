import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/workouts/domain/model/failures/reorder_workout_exercises_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';

enum SwapSupersetExercisesFailureType { reorder, invalidContent, unknown }

class SwapSupersetExercisesFailure {
  SwapSupersetExercisesFailure.reorder(this.confirmed, ReorderWorkoutExercisesFailure failure)
    : type = SwapSupersetExercisesFailureType.reorder,
      reorderFailure = failure,
      error = failure.error;

  const SwapSupersetExercisesFailure.invalidContent(this.confirmed, this.error)
    : type = SwapSupersetExercisesFailureType.invalidContent,
      reorderFailure = null;

  const SwapSupersetExercisesFailure.unknown(this.confirmed, this.error)
    : type = SwapSupersetExercisesFailureType.unknown,
      reorderFailure = null;

  final SwapSupersetExercisesFailureType type;
  final ApiError error;
  final ReorderWorkoutExercisesFailure? reorderFailure;
  final WorkoutOverviewContent confirmed;
}
