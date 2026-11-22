import 'package:fitai/core/domain/model/api_error.dart';

enum UpdateWorkoutMetadataFailureType { unknown }

class UpdateWorkoutMetadataFailure {
  const UpdateWorkoutMetadataFailure.unknown(this.error) : type = UpdateWorkoutMetadataFailureType.unknown;

  final UpdateWorkoutMetadataFailureType type;
  final ApiError error;
}
