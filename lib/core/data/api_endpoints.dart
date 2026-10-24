import 'package:equatable/equatable.dart';

import 'package:fitai/core/config/app_environment.dart';

/// API URLs selected at compile time with `--dart-define`.
///
/// Empty URLs are allowed until the backend host is configured. Call
/// [requireApiEndpoint] when creating the HTTP client to report missing config.
class ApiEndpoints extends Equatable {
  const ApiEndpoints({required this.environment, required this.endpoint});

  factory ApiEndpoints.development({String? endpoint}) => ApiEndpoints(
    environment: AppEnvironment.development,
    endpoint:
        endpoint ?? const String.fromEnvironment('API_ENDPOINT_DEVELOPMENT'),
  );

  factory ApiEndpoints.staging({String? endpoint}) => ApiEndpoints(
    environment: AppEnvironment.staging,
    endpoint: endpoint ?? const String.fromEnvironment('API_ENDPOINT_STAGING'),
  );

  factory ApiEndpoints.production({String? endpoint}) => ApiEndpoints(
    environment: AppEnvironment.production,
    endpoint:
        endpoint ?? const String.fromEnvironment('API_ENDPOINT_PRODUCTION'),
  );

  factory ApiEndpoints.forEnvironment(AppEnvironment environment) =>
      switch (environment) {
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

  bool get isConfigured => endpoint.isNotEmpty;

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
  List<Object?> get props => [environment, endpoint];
}
