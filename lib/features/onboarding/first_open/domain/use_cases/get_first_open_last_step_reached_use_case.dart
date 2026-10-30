import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/onboarding/first_open/domain/model/failures/get_first_open_last_step_reached_failure.dart';
import 'package:fitai/features/onboarding/first_open/domain/repositories/first_open_repository.dart';

class GetFirstOpenLastStepReachedUseCase {
  const GetFirstOpenLastStepReachedUseCase(this._repository);

  final FirstOpenRepository _repository;

  Either<GetFirstOpenLastStepReachedFailure, bool> execute() => _repository
      .hasReachedLastStep
      .mapFailure(GetFirstOpenLastStepReachedFailure.unknown);
}
