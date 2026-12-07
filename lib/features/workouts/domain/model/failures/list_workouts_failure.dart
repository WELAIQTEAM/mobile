import 'package:fitai/core/domain/model/api_error.dart';

enum ListWorkoutsFailureType { invalidSort, unknown }

class ListWorkoutsFailure {
  factory ListWorkoutsFailure.fromApiError(ApiError error) => error.code == 'workout.sort.invalid'
      ? ListWorkoutsFailure.invalidSort(error)
      : ListWorkoutsFailure.unknown(error);
  const ListWorkoutsFailure.invalidSort(this.error) : type = ListWorkoutsFailureType.invalidSort;
  const ListWorkoutsFailure.unknown(this.error) : type = ListWorkoutsFailureType.unknown;

  final ListWorkoutsFailureType type;
  final ApiError error;
}
