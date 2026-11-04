import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/auth/auth_entry/auth_entry_initial_params.dart';
import 'package:fitai/features/auth/domain/model/auth_destination.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';

abstract class AuthEntryViewState {
  bool get isLoading;
  String get logtoClientId;
}

class AuthEntryPresentationViewState implements AuthEntryViewState {
  const AuthEntryPresentationViewState({required this.authResult, required this.logtoClientId});

  factory AuthEntryPresentationViewState.initial(
    AuthEntryInitialParams initialParams,
    String logtoClientId,
  ) => AuthEntryPresentationViewState(
    authResult: const FutureResult<Either<AuthFailure, AuthDestination>>.empty(),
    logtoClientId: logtoClientId,
  );

  final FutureResult<Either<AuthFailure, AuthDestination>> authResult;

  @override
  final String logtoClientId;

  @override
  bool get isLoading => authResult.isPending;

  AuthEntryPresentationViewState copyWith({
    FutureResult<Either<AuthFailure, AuthDestination>>? authResult,
  }) => AuthEntryPresentationViewState(
    authResult: authResult ?? this.authResult,
    logtoClientId: logtoClientId,
  );
}
