import 'package:dartz/dartz.dart';

import 'package:fitai/features/onboarding/first_open/domain/model/first_open_failure.dart';

abstract interface class FirstOpenRepository {
  /// Whether the final feature slide has been shown at least once.
  Either<FirstOpenFailure, bool> get hasReachedLastStep;

  Future<Either<FirstOpenFailure, Unit>> markLastStepReached();
}
