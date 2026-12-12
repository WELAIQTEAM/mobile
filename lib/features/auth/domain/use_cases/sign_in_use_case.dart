import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/auth/domain/model/auth_destination.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';
import 'package:fitai/features/auth/domain/model/failures/authenticate_failure.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';
import 'package:fitai/features/auth/domain/use_cases/resolve_auth_destination_use_case.dart';

class SignInUseCase {
  const SignInUseCase(this._auth, this._resolveDestination);

  final AuthRepository _auth;
  final ResolveAuthDestinationUseCase _resolveDestination;

  Future<Either<AuthFailure, AuthDestination>> execute({
    required bool register,
  }) {
    if (!_auth.isConfigured) {
      return Future.value(
        failure(const AuthFailure(AuthFailureType.configuration)),
      );
    }
    return _auth
        .signIn(register: register)
        .mapFailure(
          (failure) => switch (failure.type) {
            AuthenticateFailureType.configuration => const AuthFailure(AuthFailureType.configuration),
            AuthenticateFailureType.unknown => const AuthFailure(AuthFailureType.signIn),
          },
        )
        .flatMap(
          (_) => _resolveDestination.execute().map<AuthDestination>(
            (destination) =>
                destination == null ? failure(const AuthFailure(AuthFailureType.session)) : success(destination),
          ),
        );
  }
}
