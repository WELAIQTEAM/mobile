import 'package:dartz/dartz.dart';

import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/splash/domain/model/launch_destination.dart';
import 'package:fitai/features/splash/domain/model/resolve_launch_failure.dart';
import 'package:fitai/features/splash/splash_initial_params.dart';

abstract class SplashViewState {
  String get appName;
  bool get isResolving;
  bool get canRetry;
}

class SplashPresentationViewState implements SplashViewState {
  const SplashPresentationViewState._({
    required this.appName,
    required this.resolveResult,
  });

  factory SplashPresentationViewState.initial(SplashInitialParams params) =>
      SplashPresentationViewState._(
        appName: params.appName,
        resolveResult:
            const FutureResult<
              Either<ResolveLaunchFailure, LaunchDestination>
            >.empty(),
      );

  @override
  final String appName;
  final FutureResult<Either<ResolveLaunchFailure, LaunchDestination>>
  resolveResult;

  @override
  bool get isResolving => resolveResult.isNotStarted || resolveResult.isPending;

  @override
  bool get canRetry =>
      resolveResult.isRejected || resolveResult.result?.isFailure == true;

  SplashPresentationViewState copyWith({
    FutureResult<Either<ResolveLaunchFailure, LaunchDestination>>?
    resolveResult,
  }) => SplashPresentationViewState._(
    appName: appName,
    resolveResult: resolveResult ?? this.resolveResult,
  );
}
