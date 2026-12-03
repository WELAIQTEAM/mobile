import 'package:dartz/dartz.dart';
import 'package:fitai/features/onboarding/domain/model/connected_agent.dart';
import 'package:fitai/features/onboarding/domain/model/failures/load_connected_agents_failure.dart';

typedef ConnectedAgentsResult = Either<LoadConnectedAgentsFailure, Map<String, ConnectedAgent>>;

class LoadConnectedAgentsUseCase {
  const LoadConnectedAgentsUseCase(this._load);
  final Future<ConnectedAgentsResult> Function() _load;
  Future<ConnectedAgentsResult> execute() => _load();
}
