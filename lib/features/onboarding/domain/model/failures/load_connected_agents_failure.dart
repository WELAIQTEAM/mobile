import 'package:fitai/core/domain/model/api_error.dart';

enum LoadConnectedAgentsFailureType { unauthenticated, unknown }

class LoadConnectedAgentsFailure {
  const LoadConnectedAgentsFailure.unauthenticated(this.error) : type = LoadConnectedAgentsFailureType.unauthenticated;
  const LoadConnectedAgentsFailure.unknown(this.error) : type = LoadConnectedAgentsFailureType.unknown;

  final LoadConnectedAgentsFailureType type;
  final ApiError error;
}
