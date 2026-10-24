import 'package:dartz/dartz.dart';
import 'package:logto_dart_sdk/logto_dart_sdk.dart';

import 'package:fitai/core/data/repository_result.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';

/// Logto owns its refresh token in secure SDK storage.
class LogtoAuthService implements AuthRepository {
  LogtoAuthService();

  static const endpoint = String.fromEnvironment('LOGTO_ENDPOINT');
  static const appId = String.fromEnvironment('LOGTO_APP_ID');
  static const apiResource = String.fromEnvironment('LOGTO_API_RESOURCE');
  static const redirectUri = String.fromEnvironment(
    'LOGTO_REDIRECT_URI',
    defaultValue: 'com.fitai.fitai://callback',
  );

  LogtoClient? _client;
  @override
  bool get isConfigured =>
      endpoint.isNotEmpty && appId.isNotEmpty && apiResource.isNotEmpty;

  LogtoClient get _configuredClient {
    if (!isConfigured) {
      throw StateError(
        'Set LOGTO_ENDPOINT, LOGTO_APP_ID and LOGTO_API_RESOURCE dart defines.',
      );
    }
    return _client ??= LogtoClient(
      config: LogtoConfig(
        endpoint: endpoint,
        appId: appId,
        resources: [apiResource],
      ),
      storageProvider: SecureStorageStrategy(),
    );
  }

  @override
  Future<Either<AuthFailure, String?>> currentSubject() =>
      captureRepository<AuthFailure, String?>(() async {
        if (!isConfigured || !await _configuredClient.isAuthenticated) {
          return null;
        }
        final subject = (await _configuredClient.idTokenClaims)?.subject;
        if (subject == null || subject.isEmpty) {
          throw StateError('Authenticated Logto session has no subject.');
        }
        return subject;
      }, (error) => AuthFailure(AuthFailureType.session, error));

  @override
  Future<Either<AuthFailure, Unit>> signIn({required bool register}) {
    if (!isConfigured) {
      return Future.value(
        failure(const AuthFailure(AuthFailureType.configuration)),
      );
    }
    return captureRepository<AuthFailure, Unit>(() async {
      await _configuredClient.signIn(
        redirectUri,
        firstScreen: register ? FirstScreen.register : FirstScreen.signIn,
      );
      return unit;
    }, (error) => AuthFailure(AuthFailureType.signIn, error));
  }

  @override
  Future<Either<AuthFailure, String?>> getAccessToken() async {
    final session = await currentSubject();
    final sessionFailure = session.getFailure();
    if (sessionFailure != null) return failure(sessionFailure);
    if (session.getSuccess() == null) return success(null);
    return captureRepository<AuthFailure, String?>(() async {
      final token = await _configuredClient.getAccessToken(
        resource: apiResource,
      );
      return _requireApiJwt(token?.token);
    }, (error) => AuthFailure(AuthFailureType.accessToken, error));
  }

  @override
  Future<Either<AuthFailure, String?>> renewAccessToken() async {
    final session = await currentSubject();
    final sessionFailure = session.getFailure();
    if (sessionFailure != null) return failure(sessionFailure);
    if (session.getSuccess() == null) return success(null);
    return captureRepository<AuthFailure, String?>(() async {
      await _configuredClient.clearAccessToken(
        resource: apiResource,
      );
      final token = await _configuredClient.getAccessToken(
        resource: apiResource,
      );
      return _requireApiJwt(token?.token);
    }, (error) => AuthFailure(AuthFailureType.refreshToken, error));
  }

  String _requireApiJwt(String? token) {
    final segments = token?.split('.') ?? const <String>[];
    if (segments.length != 3 || segments.any((segment) => segment.isEmpty)) {
      throw StateError('Logto did not issue a JWT for the API resource.');
    }
    return token!;
  }
}
