import 'package:fitai/core/domain/model/api_error.dart';

enum ListProgressExercisesFailureType { unknown }

class ListProgressExercisesFailure {
  const ListProgressExercisesFailure.unknown(this.error) : type = ListProgressExercisesFailureType.unknown;

  final ListProgressExercisesFailureType type;
  final ApiError error;
}
