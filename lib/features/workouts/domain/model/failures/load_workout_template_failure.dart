import 'package:fitai/core/domain/model/api_error.dart';

enum LoadWorkoutTemplateFailureType { unknown }

class LoadWorkoutTemplateFailure {
  const LoadWorkoutTemplateFailure.unknown(this.error) : type = LoadWorkoutTemplateFailureType.unknown;
  final LoadWorkoutTemplateFailureType type;
  final ApiError error;
}
