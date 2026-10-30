import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';

import 'package:fitai/features/onboarding/first_open/domain/model/failures/mark_first_open_last_step_reached_failure.dart';
import 'package:fitai/features/onboarding/first_open/domain/repositories/first_open_repository.dart';

class MarkFirstOpenLastStepReachedUseCase {
  const MarkFirstOpenLastStepReachedUseCase(this._repository);

  final FirstOpenRepository _repository;

  Future<Either<MarkFirstOpenLastStepReachedFailure, Unit>> execute() =>
      _repository.markLastStepReached().mapFailure(
        MarkFirstOpenLastStepReachedFailure.unknown,
      );
}
