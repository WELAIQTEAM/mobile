import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/onboarding/first_open/first_open_initial_params.dart';
import 'package:fitai/features/auth/domain/model/auth_destination.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';

abstract class FirstOpenViewState {
  bool get isLoading;
}

class FirstOpenPresentationViewState implements FirstOpenViewState {
  const FirstOpenPresentationViewState({required this.authResult});

  factory FirstOpenPresentationViewState.initial(
    FirstOpenInitialParams initialParams,
  ) => FirstOpenPresentationViewState(
    authResult: const FutureResult<Either<AuthFailure, AuthDestination>>.empty(),
  );

  final FutureResult<Either<AuthFailure, AuthDestination>> authResult;

  @override
  bool get isLoading => authResult.isPending;

  FirstOpenPresentationViewState copyWith({
    FutureResult<Either<AuthFailure, AuthDestination>>? authResult,
  }) => FirstOpenPresentationViewState(
    authResult: authResult ?? this.authResult,
  );
}
