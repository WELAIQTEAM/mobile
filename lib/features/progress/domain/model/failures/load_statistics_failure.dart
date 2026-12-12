import 'package:fitai/core/domain/model/api_error.dart';

enum LoadStatisticsFailureType { unknown }

class LoadStatisticsFailure {
  const LoadStatisticsFailure.unknown(this.error) : type = LoadStatisticsFailureType.unknown;
  final LoadStatisticsFailureType type;
  final ApiError error;
}
