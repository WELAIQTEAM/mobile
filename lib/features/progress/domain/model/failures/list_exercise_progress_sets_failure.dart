import 'package:fitai/core/domain/model/api_error.dart';

enum ListExerciseProgressSetsFailureType { unknown }

class ListExerciseProgressSetsFailure {
  const ListExerciseProgressSetsFailure.unknown(this.error) : type = ListExerciseProgressSetsFailureType.unknown;

  final ListExerciseProgressSetsFailureType type;
  final ApiError error;
}
