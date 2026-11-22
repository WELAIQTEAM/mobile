import 'package:fitai/core/domain/model/api_error.dart';

enum UpdateWorkoutSetFailureType { unknown }

class UpdateWorkoutSetFailure {
  const UpdateWorkoutSetFailure.unknown(this.error) : type = UpdateWorkoutSetFailureType.unknown;

  final UpdateWorkoutSetFailureType type;
  final ApiError error;
}
