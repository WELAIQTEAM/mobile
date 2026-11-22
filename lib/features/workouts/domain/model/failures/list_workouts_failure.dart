import 'package:fitai/core/domain/model/api_error.dart';

enum ListWorkoutsFailureType { unknown }

class ListWorkoutsFailure {
  const ListWorkoutsFailure.unknown(this.error) : type = ListWorkoutsFailureType.unknown;

  final ListWorkoutsFailureType type;
  final ApiError error;
}
