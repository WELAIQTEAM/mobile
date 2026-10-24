import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/auth/auth_entry/auth_entry_initial_params.dart';
import 'package:fitai/features/auth/domain/model/auth_destination.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';

abstract class AuthEntryViewState {
  bool get isLoading;
}

class AuthEntryPresentationViewState implements AuthEntryViewState {
  const AuthEntryPresentationViewState({required this.authResult});

  factory AuthEntryPresentationViewState.initial(
    AuthEntryInitialParams initialParams,
  ) => const AuthEntryPresentationViewState(
    authResult: FutureResult<Either<AuthFailure, AuthDestination>>.empty(),
  );

  final FutureResult<Either<AuthFailure, AuthDestination>> authResult;

  @override
  bool get isLoading => authResult.isPending;

  AuthEntryPresentationViewState copyWith({
    FutureResult<Either<AuthFailure, AuthDestination>>? authResult,
  }) =>
      AuthEntryPresentationViewState(authResult: authResult ?? this.authResult);
}
