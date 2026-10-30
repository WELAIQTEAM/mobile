import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/onboarding/domain/model/onboarding_answers.dart';
import 'package:fitai/features/onboarding/domain/model/failures/read_onboarding_answers_failure.dart';
import 'package:fitai/features/onboarding/domain/repositories/onboarding_repository.dart';

class ReadOnboardingAnswersUseCase {
  const ReadOnboardingAnswersUseCase(this._repository);

  final OnboardingRepository _repository;

  Either<ReadOnboardingAnswersFailure, OnboardingAnswers> execute({
    String? subject,
  }) => _repository
      .read(subject: subject)
      .mapFailure(ReadOnboardingAnswersFailure.unknown);
}
