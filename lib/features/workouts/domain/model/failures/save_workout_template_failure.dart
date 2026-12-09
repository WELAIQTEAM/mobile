import 'package:fitai/core/domain/model/api_error.dart';

enum SaveWorkoutTemplateFailureType { unknown }

class SaveWorkoutTemplateFailure {
  const SaveWorkoutTemplateFailure.unknown(this.error) : type = SaveWorkoutTemplateFailureType.unknown;
  final SaveWorkoutTemplateFailureType type;
  final ApiError error;
}
