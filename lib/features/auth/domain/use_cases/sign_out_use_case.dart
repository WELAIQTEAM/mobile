import 'package:dartz/dartz.dart';
import 'package:fitai/features/auth/domain/model/failures/sign_out_failure.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';

class SignOutUseCase {
  const SignOutUseCase(this._repository, [this._onSignedOut]);

  final void Function()? _onSignedOut;

  final AuthRepository _repository;

  Future<Either<SignOutFailure, Unit>> execute() async {
    final result = await _repository.signOut();
    if (result.fold((failure) => failure.localSessionEnded, (_) => true)) _onSignedOut?.call();
    return result;
  }
}
