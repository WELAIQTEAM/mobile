import 'package:dartz/dartz.dart';

import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/data/json_values.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';
import 'package:fitai/features/auth/domain/model/auth_tokens.dart';
import 'package:fitai/features/auth/domain/repositories/refresh_token_repository.dart';
import 'package:fitai/features/auth/data/auth_tokens_json_mapper.dart';

/// The supplied service must use a separate Dio without AuthInterceptor.
class DioRefreshTokenRepository implements RefreshTokenRepository {
  const DioRefreshTokenRepository(this._api);

  final DioService _api;

  @override
  Future<Either<AuthFailure, AuthTokens>> refresh(String refreshToken) =>
      _api.post(
        services: ApiServices.auth,
        method: '/refresh',
        data: {'refresh_token': refreshToken},
        mappingFunc: (data) => AuthTokensJsonMapper.fromJson(jsonObject(data)),
        errorMappingFunc: (error) =>
            AuthFailure(AuthFailureType.refreshToken, error),
        httpErrorMappingFunc: (error) =>
            AuthFailure(AuthFailureType.refreshToken, error),
      );
}
