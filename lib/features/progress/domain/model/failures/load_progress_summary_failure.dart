import 'package:fitai/core/domain/model/api_error.dart';

enum LoadProgressSummaryFailureType { unknown }

class LoadProgressSummaryFailure {
  const LoadProgressSummaryFailure.unknown(this.error) : type = LoadProgressSummaryFailureType.unknown;

  final LoadProgressSummaryFailureType type;
  final ApiError error;
}
