import 'package:dartz/dartz.dart';

import 'package:fitai/features/onboarding/domain/model/onboarding_answers.dart';
import 'package:fitai/features/onboarding/domain/model/onboarding_failure.dart';
import 'package:fitai/features/onboarding/domain/repositories/onboarding_repository.dart';

class LoadOnboardingAnswersUseCase {
  const LoadOnboardingAnswersUseCase(this._repository);

  final OnboardingRepository _repository;

  Either<OnboardingFailure, OnboardingAnswers> execute({String? subject}) =>
      _repository.read(subject: subject);
}
