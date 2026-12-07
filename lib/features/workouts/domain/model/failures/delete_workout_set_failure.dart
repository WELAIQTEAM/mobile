import 'package:fitai/core/domain/model/api_error.dart';

enum DeleteWorkoutSetFailureType { workoutMissing, notRunning, unknown }

class DeleteWorkoutSetFailure {
  const DeleteWorkoutSetFailure.workoutMissing(this.error) : type = DeleteWorkoutSetFailureType.workoutMissing;
  const DeleteWorkoutSetFailure.notRunning(this.error) : type = DeleteWorkoutSetFailureType.notRunning;
  const DeleteWorkoutSetFailure.unknown(this.error) : type = DeleteWorkoutSetFailureType.unknown;

  final DeleteWorkoutSetFailureType type;
  final ApiError error;
}
