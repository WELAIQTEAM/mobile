import 'package:dio/dio.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';

class AuthInterceptor extends Interceptor {
  AuthInterceptor({required AuthRepository authRepository})
    : _auth = authRepository;

  static const skipAuthExtraKey = 'skipAuth';
  static const _authorizationHeader = 'Authorization';

  final AuthRepository _auth;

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
}
