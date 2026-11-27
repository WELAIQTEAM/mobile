import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/onboarding/first_open/domain/model/first_open_failure.dart';
import 'package:fitai/features/onboarding/first_open/first_open_initial_params.dart';

abstract class FirstOpenViewState {
  bool get isOpeningAuth;
}

class FirstOpenPresentationViewState implements FirstOpenViewState {
  const FirstOpenPresentationViewState({
    required this.completionResult,
  });

  factory FirstOpenPresentationViewState.initial(
    FirstOpenInitialParams initialParams,
  ) => const FirstOpenPresentationViewState(
    completionResult: FutureResult<Either<FirstOpenFailure, Unit>>.empty(),
  );

  final FutureResult<Either<FirstOpenFailure, Unit>> completionResult;

  @override
  bool get isOpeningAuth => completionResult.isPending;

  FirstOpenPresentationViewState copyWith({
    FutureResult<Either<FirstOpenFailure, Unit>>? completionResult,
  }) => FirstOpenPresentationViewState(
    completionResult: completionResult ?? this.completionResult,
  );
}
