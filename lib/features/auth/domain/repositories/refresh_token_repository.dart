import 'package:dartz/dartz.dart';

import 'package:fitai/features/auth/domain/model/auth_failure.dart';
import 'package:fitai/features/auth/domain/model/auth_tokens.dart';

abstract interface class RefreshTokenRepository {
  Future<Either<AuthFailure, AuthTokens>> refresh(String refreshToken);
}
