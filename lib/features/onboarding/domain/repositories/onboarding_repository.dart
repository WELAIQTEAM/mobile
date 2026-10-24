import 'package:dartz/dartz.dart';

import 'package:fitai/features/onboarding/domain/model/onboarding_answers.dart';
import 'package:fitai/features/onboarding/domain/model/onboarding_failure.dart';

abstract class OnboardingRepository {
  Either<OnboardingFailure, OnboardingAnswers> read({String? subject});
  Either<OnboardingFailure, bool> isCompleteFor({String? subject});
  Future<Either<OnboardingFailure, Unit>> save(
    OnboardingAnswers answers, {
    String? subject,
  });
}
