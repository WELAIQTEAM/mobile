import 'package:fitai/core/domain/model/api_error.dart';

enum DeleteWorkoutSetFailureType { unknown }

class DeleteWorkoutSetFailure {
  const DeleteWorkoutSetFailure.unknown(this.error) : type = DeleteWorkoutSetFailureType.unknown;

  final DeleteWorkoutSetFailureType type;
  final ApiError error;
}
