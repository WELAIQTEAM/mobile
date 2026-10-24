import 'package:dartz/dartz.dart';

import 'package:fitai/features/onboarding/domain/model/onboarding_answers.dart';
import 'package:fitai/features/onboarding/domain/model/onboarding_failure.dart';
import 'package:fitai/features/onboarding/domain/repositories/onboarding_repository.dart';

class FinishOnboardingUseCase {
  const FinishOnboardingUseCase(this._repository);

  final OnboardingRepository _repository;

  Future<Either<OnboardingFailure, Unit>> execute(
    OnboardingAnswers answers, {
    required String? subject,
  }) => _repository.save(answers, subject: subject);
}
