import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/auth/domain/model/auth_destination.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';
import 'package:fitai/features/profile/domain/model/profile_failure.dart';
import 'package:fitai/features/profile/domain/repositories/profile_repository.dart';

class ResolveAuthDestinationUseCase {
  const ResolveAuthDestinationUseCase(this._auth, this._profiles, [this._selectSession]);

  final void Function(String?)? _selectSession;

  final AuthRepository _auth;
  final ProfileRepository _profiles;

  Future<Either<AuthFailure, AuthDestination?>> execute() => _auth.currentSubject().flatMap((subject) {
    _selectSession?.call(subject);
    if (subject == null) {
      return Future.value(success<AuthFailure, AuthDestination?>(null));
    }
    return _profiles.getProfile().then(
      (result) => result.fold<Either<AuthFailure, AuthDestination?>>(
        (error) => error.type == ProfileFailureType.notFound
            ? success<AuthFailure, AuthDestination?>(
                AuthDestination(subject: subject, hasProfile: false),
              )
            : failure<AuthFailure, AuthDestination?>(
                AuthFailure(AuthFailureType.profile, error),
              ),
        (_) => success<AuthFailure, AuthDestination?>(
          AuthDestination(subject: subject, hasProfile: true),
        ),
      ),
    );
  });
}
