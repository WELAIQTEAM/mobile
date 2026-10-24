import 'package:dartz/dartz.dart';

import 'package:fitai/features/onboarding/first_open/domain/model/first_open_failure.dart';
import 'package:fitai/features/onboarding/first_open/domain/repositories/first_open_repository.dart';

class CompleteFirstOpenUseCase {
  const CompleteFirstOpenUseCase(this._repository);

  final FirstOpenRepository _repository;

  Future<Either<FirstOpenFailure, Unit>> execute() =>
      _repository.markLastStepReached();
}
