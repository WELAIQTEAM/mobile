import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/onboarding/first_open/domain/model/first_open_failure.dart';
import 'package:fitai/features/onboarding/first_open/first_open_initial_params.dart';

abstract class FirstOpenViewState {
  int get step;
  bool get isOpeningAuth;
}

class FirstOpenPresentationViewState implements FirstOpenViewState {
  const FirstOpenPresentationViewState({
    required this.step,
    required this.reachResult,
    required this.completionResult,
  });

  factory FirstOpenPresentationViewState.initial(
    FirstOpenInitialParams initialParams,
  ) => const FirstOpenPresentationViewState(
    step: 0,
    reachResult: FutureResult<Either<FirstOpenFailure, Unit>>.empty(),
    completionResult: FutureResult<Either<FirstOpenFailure, Unit>>.empty(),
  );

  @override
  final int step;
  final FutureResult<Either<FirstOpenFailure, Unit>> reachResult;
  final FutureResult<Either<FirstOpenFailure, Unit>> completionResult;

  @override
  bool get isOpeningAuth => completionResult.isPending;

  FirstOpenPresentationViewState copyWith({
    int? step,
    FutureResult<Either<FirstOpenFailure, Unit>>? reachResult,
    FutureResult<Either<FirstOpenFailure, Unit>>? completionResult,
  }) => FirstOpenPresentationViewState(
    step: step ?? this.step,
    reachResult: reachResult ?? this.reachResult,
    completionResult: completionResult ?? this.completionResult,
  );
}
