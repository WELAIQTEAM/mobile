import 'package:fitai/core/domain/model/api_error.dart';

enum DeleteWorkoutFailureType { unknown }

class DeleteWorkoutFailure {
  const DeleteWorkoutFailure.unknown(this.error) : type = DeleteWorkoutFailureType.unknown;

  final DeleteWorkoutFailureType type;
  final ApiError error;
}
