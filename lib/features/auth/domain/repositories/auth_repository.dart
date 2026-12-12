import 'package:dartz/dartz.dart';

import 'package:fitai/features/auth/domain/model/failures/authenticate_failure.dart';
import 'package:fitai/features/auth/domain/model/failures/get_access_token_failure.dart';
import 'package:fitai/features/auth/domain/model/failures/get_current_subject_failure.dart';
import 'package:fitai/features/auth/domain/model/failures/get_profile_identity_failure.dart';
import 'package:fitai/features/auth/domain/model/failures/sign_out_failure.dart';

typedef ProfileIdentity = ({String? name, String? photo});

abstract interface class AuthRepository {
  bool get isConfigured;
  Future<Either<GetProfileIdentityFailure, ProfileIdentity?>> profileIdentity();

  /// Returns null when there is no session. A session without a subject is invalid.
  Future<Either<GetCurrentSubjectFailure, String?>> currentSubject();

  Future<Either<AuthenticateFailure, Unit>> signIn({required bool register});

  Future<Either<SignOutFailure, Unit>> signOut();

  Future<Either<GetAccessTokenFailure, String?>> getAccessToken();
}
