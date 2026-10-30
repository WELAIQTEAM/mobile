import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';

import 'package:fitai/features/auth/domain/model/failures/authenticate_failure.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';

class AuthenticateUseCase {
  const AuthenticateUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<AuthenticateFailure, Unit>> execute({required bool register}) =>
      _repository
          .signIn(register: register)
          .mapFailure(AuthenticateFailure.unknown);
}
