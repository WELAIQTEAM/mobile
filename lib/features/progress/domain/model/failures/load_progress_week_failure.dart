import 'package:fitai/core/domain/model/api_error.dart';

enum LoadProgressWeekFailureType { history, plans, unknown }

class LoadProgressWeekFailure {
  const LoadProgressWeekFailure.history(this.error) : type = LoadProgressWeekFailureType.history;
  const LoadProgressWeekFailure.plans(this.error) : type = LoadProgressWeekFailureType.plans;
  const LoadProgressWeekFailure.unknown(this.error) : type = LoadProgressWeekFailureType.unknown;

  final LoadProgressWeekFailureType type;
  final ApiError error;
}
