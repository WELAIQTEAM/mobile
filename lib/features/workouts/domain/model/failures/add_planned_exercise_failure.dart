import 'package:fitai/core/domain/model/api_error.dart';

enum AddPlannedExerciseFailureType { unknown }

class AddPlannedExerciseFailure {
  const AddPlannedExerciseFailure.unknown(this.error) : type = AddPlannedExerciseFailureType.unknown;
  final ApiError error;
  final AddPlannedExerciseFailureType type;
}
