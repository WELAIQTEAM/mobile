import 'package:equatable/equatable.dart';
import 'package:fitai/core/config/app_environment.dart';

/// API and Logto settings for the selected environment.
///
/// Endpoint and Logto values are defined here for each environment.
/// Call [requireApiEndpoint] when creating the HTTP client.
class ApiEndpoints extends Equatable {
  const ApiEndpoints({
    required this.environment,
    required this.endpoint,
    required this.logtoEndpoint,
    required this.logtoAppId,
    required this.logtoApiResource,
    required this.logtoRedirectUri,
  });

  factory ApiEndpoints.development() => ApiEndpoints(
    environment: AppEnvironment.development,
    endpoint: const String.fromEnvironment('API_ENDPOINT_DEVELOPMENT', defaultValue: 'http://127.0.0.1:8000'),
    logtoEndpoint: 'http://127.0.0.1:3001/',
    logtoAppId: 'stblbucq7qo4sbbjxtex7',
    logtoApiResource: 'https://api.fitness.local',
    logtoRedirectUri: 'com.fitai.fitai://callback',
  );

  factory ApiEndpoints.staging() => ApiEndpoints(
    environment: AppEnvironment.staging,
    endpoint: const String.fromEnvironment('API_ENDPOINT_STAGING'),
    logtoEndpoint: '',
    logtoAppId: '',
    logtoApiResource: '',
    logtoRedirectUri: 'com.fitai.fitai://callback',
  );

  factory ApiEndpoints.production() => ApiEndpoints(
    environment: AppEnvironment.production,
    endpoint: const String.fromEnvironment('API_ENDPOINT_PRODUCTION', defaultValue: 'https://api.mindoo.ru'),
    logtoEndpoint: 'https://auth.mindoo.ru',
    logtoAppId: '0cngito0fnm7m8fugxn23',
    logtoApiResource: 'https://api.mindoo.ru',
    logtoRedirectUri: 'com.fitai.fitai://callback',
  );

  factory ApiEndpoints.forEnvironment(AppEnvironment environment) => switch (environment) {
    AppEnvironment.development => ApiEndpoints.development(),
    AppEnvironment.staging => ApiEndpoints.staging(),
    AppEnvironment.production => ApiEndpoints.production(),
  };

  final AppEnvironment environment;
  final String endpoint;
  final String logtoEndpoint;
  final String logtoAppId;
  final String logtoApiResource;
  final String logtoRedirectUri;

  /// Public connector address configured by the MCP deployment.
  String get mcpConnectionLink {
    const configured = String.fromEnvironment('MCP_RESOURCE_URL');
    return configured.isNotEmpty ? configured : Uri.parse(requireApiEndpoint()).resolve('/mcp').toString();
  }

  bool get isConfigured => endpoint.isNotEmpty;
  bool get isLogtoConfigured =>
      logtoEndpoint.isNotEmpty && logtoAppId.isNotEmpty && logtoApiResource.isNotEmpty && logtoRedirectUri.isNotEmpty;

  String requireApiEndpoint() {
    if (endpoint.isEmpty) {
      throw StateError(
        'Configure the API endpoint for ${environment.name} in ApiEndpoints.',
      );
    }
    return endpoint;
  }

  @override
  List<Object?> get props => [
    environment,
    endpoint,
    logtoEndpoint,
    logtoAppId,
    logtoApiResource,
    logtoRedirectUri,
  ];
}
