import 'package:dartz/dartz.dart';

import 'package:fitai/features/auth/domain/model/auth_failure.dart';
import 'package:fitai/features/auth/domain/model/auth_tokens.dart';

abstract interface class AuthTokenStorage {
  Future<Either<AuthFailure, AuthTokens?>> read();

  Future<Either<AuthFailure, Unit>> save(AuthTokens tokens);

  Future<Either<AuthFailure, Unit>> clear();
}
