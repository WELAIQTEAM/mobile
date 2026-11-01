import 'package:equatable/equatable.dart';
import 'package:fitai/core/config/app_environment.dart';

/// API and Logto settings selected by `APP_ENV`.
///
/// API URLs use compile-time defines. Logto defaults are defined per environment
/// here and can be overridden with environment-specific compile-time defines.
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

  factory ApiEndpoints.development({String? endpoint}) => ApiEndpoints(
    environment: AppEnvironment.development,
    endpoint: 'http://10.0.2.2:8000',
    logtoEndpoint: 'http://10.0.2.2:3001/',
    logtoAppId: 'stblbucq7qo4sbbjxtex7',
    logtoApiResource: 'https://api.fitness.local',
    logtoRedirectUri: 'com.fitai.fitai://callback',
  );

  factory ApiEndpoints.staging({String? endpoint}) => ApiEndpoints(
    environment: AppEnvironment.staging,
    endpoint: endpoint ?? const String.fromEnvironment('API_ENDPOINT_STAGING'),
    logtoEndpoint: const String.fromEnvironment('LOGTO_ENDPOINT_STAGING'),
    logtoAppId: const String.fromEnvironment('LOGTO_APP_ID_STAGING'),
    logtoApiResource: const String.fromEnvironment(
      'LOGTO_API_RESOURCE_STAGING',
    ),
    logtoRedirectUri: const String.fromEnvironment(
      'LOGTO_REDIRECT_URI_STAGING',
      defaultValue: 'com.fitai.fitai://callback',
    ),
  );

  factory ApiEndpoints.production({String? endpoint}) => ApiEndpoints(
    environment: AppEnvironment.production,
    endpoint:
        endpoint ?? const String.fromEnvironment('API_ENDPOINT_PRODUCTION', defaultValue: 'https://api.mindoo.ru'),
    logtoEndpoint: const String.fromEnvironment('LOGTO_ENDPOINT_PRODUCTION', defaultValue: 'https://auth.mindoo.ru'),
    logtoAppId: const String.fromEnvironment('LOGTO_APP_ID_PRODUCTION', defaultValue: 'b4y59n05sognsan7xwjas'),
    logtoApiResource: const String.fromEnvironment(
      'LOGTO_API_RESOURCE_PRODUCTION',
      defaultValue: 'https://api.fitness.local',
    ),
    logtoRedirectUri: const String.fromEnvironment(
      'LOGTO_REDIRECT_URI_PRODUCTION',
      defaultValue: 'com.fitai.fitai://callback',
    ),
  );

  factory ApiEndpoints.forEnvironment(AppEnvironment environment) => switch (environment) {
    AppEnvironment.development => ApiEndpoints.development(),
    AppEnvironment.staging => ApiEndpoints.staging(),
    AppEnvironment.production => ApiEndpoints.production(),
  };

  factory ApiEndpoints.fromBuildEnvironment() {
    const environmentName = String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'development',
    );
    return ApiEndpoints.forEnvironment(
      AppEnvironment.fromName(environmentName),
    );
  }

  final AppEnvironment environment;
  final String endpoint;
  final String logtoEndpoint;
  final String logtoAppId;
  final String logtoApiResource;
  final String logtoRedirectUri;

  bool get isConfigured => endpoint.isNotEmpty;
  bool get isLogtoConfigured =>
      logtoEndpoint.isNotEmpty && logtoAppId.isNotEmpty && logtoApiResource.isNotEmpty && logtoRedirectUri.isNotEmpty;

  String requireApiEndpoint() {
    if (endpoint.isEmpty) {
      final define = switch (environment) {
        AppEnvironment.development => 'API_ENDPOINT_DEVELOPMENT',
        AppEnvironment.staging => 'API_ENDPOINT_STAGING',
        AppEnvironment.production => 'API_ENDPOINT_PRODUCTION',
      };
      throw StateError(
        'Set --dart-define=$define=<url> for ${environment.name}.',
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
