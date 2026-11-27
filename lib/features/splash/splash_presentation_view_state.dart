import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/splash/domain/model/launch_destination.dart';
import 'package:fitai/features/splash/domain/model/resolve_launch_failure.dart';
import 'package:fitai/features/splash/splash_initial_params.dart';

abstract class SplashViewState {
  bool get canRetry;
}

class SplashPresentationViewState implements SplashViewState {
  const SplashPresentationViewState._({
    required this.resolveResult,
  });

  factory SplashPresentationViewState.initial(SplashInitialParams params) => SplashPresentationViewState._(
    resolveResult: const FutureResult<Either<ResolveLaunchFailure, LaunchDestination>>.empty(),
  );

  final FutureResult<Either<ResolveLaunchFailure, LaunchDestination>> resolveResult;

  @override
  bool get canRetry => resolveResult.isRejected || resolveResult.result?.isFailure == true;

  SplashPresentationViewState copyWith({
    FutureResult<Either<ResolveLaunchFailure, LaunchDestination>>? resolveResult,
  }) => SplashPresentationViewState._(
    resolveResult: resolveResult ?? this.resolveResult,
  );
}
