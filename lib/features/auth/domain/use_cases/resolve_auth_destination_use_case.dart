import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/auth/domain/model/auth_destination.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';
import 'package:fitai/features/profile/domain/repositories/profile_repository.dart';

class ResolveAuthDestinationUseCase {
  const ResolveAuthDestinationUseCase(this._auth, this._profiles);

  final AuthRepository _auth;
  final ProfileRepository _profiles;

  Future<Either<AuthFailure, AuthDestination?>> execute() =>
      _auth.currentSubject().flatMap((subject) {
        if (subject == null) {
          return Future.value(success<AuthFailure, AuthDestination?>(null));
        }
        return _profiles
            .getProfile()
            .mapFailure((error) => AuthFailure(AuthFailureType.profile, error))
            .mapSuccess<AuthDestination?>(
              (profile) => AuthDestination(
                subject: subject,
                hasProfile: profile != null,
              ),
            );
      });
}
