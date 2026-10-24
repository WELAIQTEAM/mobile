import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/onboarding/domain/model/onboarding_answers.dart';
import 'package:fitai/features/onboarding/domain/model/onboarding_failure.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_initial_params.dart';

abstract class OnboardingViewState {
  int get step;
  OnboardingAnswers get answers;
  bool get isSaving;
}

class OnboardingPresentationViewState implements OnboardingViewState {
  const OnboardingPresentationViewState({
    required this.step,
    required this.answers,
    required this.saveResult,
  });

  factory OnboardingPresentationViewState.initial(
    OnboardingInitialParams params,
  ) => OnboardingPresentationViewState(
    step: 0,
    answers: const OnboardingAnswers(),
    saveResult: const FutureResult<Either<OnboardingFailure, Unit>>.empty(),
  );

  @override
  final int step;
  @override
  final OnboardingAnswers answers;
  final FutureResult<Either<OnboardingFailure, Unit>> saveResult;

  @override
  bool get isSaving => saveResult.isPending;

  OnboardingPresentationViewState copyWith({
    int? step,
    OnboardingAnswers? answers,
    FutureResult<Either<OnboardingFailure, Unit>>? saveResult,
  }) => OnboardingPresentationViewState(
    step: step ?? this.step,
    answers: answers ?? this.answers,
    saveResult: saveResult ?? this.saveResult,
  );
}
