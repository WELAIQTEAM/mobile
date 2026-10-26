import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/onboarding/domain/model/onboarding_answers.dart';
import 'package:fitai/features/onboarding/domain/model/onboarding_failure.dart';
import 'package:fitai/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:fitai/features/profile/domain/repositories/profile_repository.dart';

class FinishOnboardingUseCase {
  const FinishOnboardingUseCase(this._repository, this._profiles);

  final OnboardingRepository _repository;
  final ProfileRepository _profiles;

  Future<Either<OnboardingFailure, Unit>> execute(
    OnboardingAnswers answers, {
    required String? subject,
  }) async {
    final result = await _profiles.saveProfile(
      gender: answers.gender,
      weightKg: answers.weightKg,
      maxPushUps: answers.pushUps ?? 0,
      benchPressKg: answers.benchPressKg ?? 0,
      squatKg: answers.squatKg ?? 0,
    );
    final profileFailure = result.getFailure();
    if (profileFailure != null) {
      return failure(
        OnboardingFailure(OnboardingFailureType.saveProfile, profileFailure),
      );
    }
    return _repository.save(answers, subject: subject);
  }
}
