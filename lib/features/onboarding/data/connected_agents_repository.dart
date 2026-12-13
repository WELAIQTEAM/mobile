import 'dart:async';
import 'package:dio/dio.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/data/api_error_mapper.dart';
import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/features/onboarding/domain/model/connected_agent.dart';
import 'package:fitai/features/onboarding/domain/model/failures/load_connected_agents_failure.dart';
import 'package:fitai/features/onboarding/domain/use_cases/load_connected_agents_use_case.dart';

class ConnectedAgentsRepository {
  const ConnectedAgentsRepository(this._http);
  final DioService _http;

  Future<ConnectedAgentsResult> load() async {
    final cancel = CancelToken();
    final deadline = Timer(const Duration(seconds: 15), cancel.cancel);
    try {
      return await _http.get(
        services: ApiServices.profiles,
        method: '/me/agents',
        cancelToken: cancel,
        mappingFunc: (json) {
          final agents = <String, ConnectedAgent>{};
          for (final row in json['agents'] as List) {
            final id = (row['clientId'] ?? row['client_id']) as String;
            final provider = row['provider'] as String;
            if (id.isEmpty || provider.isEmpty) throw const FormatException('Invalid agent');
            agents[id] = ConnectedAgent(
              clientId: id,
              provider: provider == 'cursor' ? 'grok' : provider,
              lastSeenAt: DateTime.parse((row['lastSeenAt'] ?? row['last_seen_at']) as String).toUtc(),
            );
          }
          return Map.unmodifiable(agents);
        },
        errorMappingFunc: (error) => LoadConnectedAgentsFailure.unknown(
          cancel.isCancelled ? const ApiError(type: ApiErrorType.timeout) : mapApiError(error),
        ),
        httpErrorMappingFunc: (response) {
          final error = mapApiError(response);
          return error.statusCode == 401
              ? LoadConnectedAgentsFailure.unauthenticated(error)
              : LoadConnectedAgentsFailure.unknown(error);
        },
      );
    } finally {
      deadline.cancel();
    }
  }
}
