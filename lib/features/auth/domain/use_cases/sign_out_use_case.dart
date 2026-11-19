import 'package:dartz/dartz.dart';
import 'package:fitai/features/auth/domain/model/failures/sign_out_failure.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';

class SignOutUseCase {
  const SignOutUseCase(this._repository);

  final AuthRepository _repository;

  Future<Either<SignOutFailure, Unit>> execute() => _repository.signOut();
}
