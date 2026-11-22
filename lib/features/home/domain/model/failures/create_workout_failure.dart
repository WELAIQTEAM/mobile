import 'package:fitai/core/domain/model/api_error.dart';

enum CreateWorkoutFailureType { unknown }

class CreateWorkoutFailure {
  const CreateWorkoutFailure.unknown(this.error) : type = CreateWorkoutFailureType.unknown;

  final CreateWorkoutFailureType type;
  final ApiError error;
}
