import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({required Dio apiDio, required AuthRepository authRepository})
    : _apiDio = apiDio,
      _auth = authRepository;

  static const skipAuthExtraKey = 'skipAuth';
  static const _retriedAfterRefreshKey = 'authRetriedAfterRefresh';
  static const _authorizationHeader = 'Authorization';

  final Dio _apiDio;
  final AuthRepository _auth;
  Future<Either<AuthFailure, String?>>? _refreshInFlight;

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthExtraKey] == true) {
      handler.next(options);
      return;
    }

    try {
      final token = await _auth.getAccessToken().getOrThrow();
      if (token != null) {
        options.headers[_authorizationHeader] = 'Bearer $token';
      }
      handler.next(options);
    } catch (error, stackTrace) {
      handler.reject(
        DioException(
          requestOptions: options,
          error: error,
          stackTrace: stackTrace,
          message: 'Could not load the Logto access token.',
        ),
      );
    }
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        request.extra[skipAuthExtraKey] == true ||
        request.extra[_retriedAfterRefreshKey] == true ||
        request.headers[_authorizationHeader] == null) {
      handler.next(err);
      return;
    }

    try {
      final token = (await _renewOnce()).getSuccess();
      if (token == null) {
        handler.next(err);
        return;
      }
      request
        ..extra[_retriedAfterRefreshKey] = true
        ..headers[_authorizationHeader] = 'Bearer $token';
      handler.resolve(await _apiDio.fetch<dynamic>(request));
    } on DioException catch (replayError) {
      handler.reject(replayError);
    } catch (_) {
      handler.next(err);
    }
  }

  Future<Either<AuthFailure, String?>> _renewOnce() {
    final inFlight = _refreshInFlight;
    if (inFlight != null) return inFlight;
    final refresh = _auth.renewAccessToken();
    _refreshInFlight = refresh;
    return refresh.whenComplete(() {
      if (identical(_refreshInFlight, refresh)) _refreshInFlight = null;
    });
  }
}
