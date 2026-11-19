import 'package:dartz/dartz.dart';

import 'package:fitai/features/auth/domain/model/auth_failure.dart';
import 'package:fitai/features/auth/domain/model/failures/sign_out_failure.dart';

abstract interface class AuthRepository {
  bool get isConfigured;

  /// Returns null when there is no session. A session without a subject is invalid.
  Future<Either<AuthFailure, String?>> currentSubject();

  Future<Either<AuthFailure, Unit>> signIn({required bool register});

  Future<Either<SignOutFailure, Unit>> signOut();

  Future<Either<AuthFailure, String?>> getAccessToken();
}
