import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/onboarding/domain/model/onboarding_answers.dart';
import 'package:fitai/features/onboarding/domain/model/failures/save_onboarding_answers_failure.dart';
import 'package:fitai/features/onboarding/domain/repositories/onboarding_repository.dart';

class SaveOnboardingAnswersUseCase {
  const SaveOnboardingAnswersUseCase(this._repository);

  final OnboardingRepository _repository;

  Future<Either<SaveOnboardingAnswersFailure, Unit>> execute(
    OnboardingAnswers answers, {
    String? subject,
  }) => _repository
      .save(answers, subject: subject)
      .mapFailure(SaveOnboardingAnswersFailure.unknown);
}
