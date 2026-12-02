import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:logto_dart_sdk/logto_dart_sdk.dart';

import 'package:fitai/core/data/api_endpoints.dart';
import 'package:fitai/core/data/repository_result.dart';
import 'package:fitai/core/logging/app_logger.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';
import 'package:fitai/features/auth/domain/model/failures/sign_out_failure.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';

/// Logto owns its refresh token in secure SDK storage.
class LogtoAuthService implements AuthRepository {
  LogtoAuthService(this._endpoints, this._logger);

  final ApiEndpoints _endpoints;
  final AppLogger _logger;

  LogtoClient? _client;
  @override
  bool get isConfigured => _endpoints.isLogtoConfigured;

  LogtoClient get _configuredClient {
    if (!isConfigured) {
      throw StateError(
        'Configure Logto for ${_endpoints.environment.name} in ApiEndpoints.',
      );
    }
    return _client ??= LogtoClient(
      config: LogtoConfig(
        endpoint: _endpoints.logtoEndpoint,
        appId: _endpoints.logtoAppId,
        resources: [_endpoints.logtoApiResource],
      ),
      storageProvider: SecureStorageStrategy(),
    );
  }

  @override
  Future<Either<AuthFailure, ProfileIdentity?>> profileIdentity() =>
      captureRepository<AuthFailure, ProfileIdentity?>(() async {
        if (!isConfigured || !await _configuredClient.isAuthenticated) return null;
        final claims = await _configuredClient.idTokenClaims;
        if (claims == null) return null;
        return (name: claims.name ?? claims.username, photo: claims.picture);
      }, (error) => AuthFailure(AuthFailureType.session, error));

  @override
  Future<Either<AuthFailure, String?>> currentSubject() => captureRepository<AuthFailure, String?>(() async {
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
    final host = Uri.parse(_endpoints.logtoEndpoint).host;
    final elapsed = Stopwatch()..start();
    _logger.info('Logto sign-in started ($host).');
    return captureRepository<AuthFailure, Unit>(
      () async {
        await _configuredClient.signIn(
          _endpoints.logtoRedirectUri,
          firstScreen: register ? FirstScreen.register : FirstScreen.signIn,
        );
        _logger.info('Logto sign-in completed after ${elapsed.elapsedMilliseconds} ms ($host).');
        return unit;
      },
      (error) {
        _logger.warning('Logto sign-in failed after ${elapsed.elapsedMilliseconds} ms ($host, ${error.runtimeType}).');
        return AuthFailure(AuthFailureType.signIn, error);
      },
    );
  }

  @override
  Future<Either<SignOutFailure, Unit>> signOut() async {
    try {
      final client = _configuredClient;
      if (!await client.isAuthenticated) return success(unit);
      try {
        await client.signOut(_endpoints.logtoRedirectUri);
      } catch (error) {
        // Logto clears its tokens before waiting for the Android browser callback.
        if (await client.isAuthenticated) return failure(SignOutFailure(error));
        if (error is PlatformException && error.code == 'CANCELED') {
          return failure(SignOutFailure.browserCancelled(error));
        }
        return failure(SignOutFailure.browserFailed(error));
      }
      return success(unit);
    } catch (error) {
      return failure(SignOutFailure(error));
    }
  }

  @override
  Future<Either<AuthFailure, String?>> getAccessToken() async {
    final session = await currentSubject();
    final sessionFailure = session.getFailure();
    if (sessionFailure != null) return failure(sessionFailure);
    if (session.getSuccess() == null) return success(null);
    return captureRepository<AuthFailure, String?>(() async {
      final token = await _configuredClient.getAccessToken(
        resource: _endpoints.logtoApiResource,
      );
      return _requireApiJwt(token?.token);
    }, (error) => AuthFailure(AuthFailureType.accessToken, error));
  }

  String _requireApiJwt(String? token) {
    final segments = token?.split('.') ?? const <String>[];
    if (segments.length != 3 || segments.any((segment) => segment.isEmpty)) {
      throw StateError('Logto did not issue a JWT for the API resource.');
    }
    return token!;
  }
}
