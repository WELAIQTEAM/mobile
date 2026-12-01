import 'dart:async';

import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/splash/domain/model/launch_destination.dart';
import 'package:fitai/features/splash/domain/use_cases/resolve_launch_destination_use_case.dart';
import 'package:fitai/features/splash/splash_navigator.dart';
import 'package:fitai/features/splash/splash_presentation_view_state.dart';
import 'package:fitai/features/splash/presentation/resolve_launch_failure_displayable_error.dart';

class SplashViewModel extends AppCubit<SplashViewState> {
  SplashViewModel(super.initialState, this._navigator, this._resolveLaunchUseCase, [this._prefetchHome]);

  final Future<void> Function()? _prefetchHome;

  final SplashNavigator _navigator;
  final ResolveLaunchDestinationUseCase _resolveLaunchUseCase;

  final _animationFinished = Completer<void>();

  void onAnimationFinished() {
    if (!_animationFinished.isCompleted) _animationFinished.complete();
  }

  @override
  void onClose() => onAnimationFinished();

  SplashPresentationViewState get _current => state as SplashPresentationViewState;

  @override
  void onInit() => resolveDestination();

  Future<void> resolveDestination() async {
    if (_current.resolveResult.isPending) return;
    await _resolveLaunchUseCase
        .execute()
        .then((result) async {
          if (!isClosed && result.getSuccess()?.type == LaunchDestinationType.home) {
            unawaited(_prefetchHome?.call());
          }
          await _animationFinished.future;
          return result;
        })
        .doOn(
          success: (destination) {
            if (!isClosed) _openDestination(destination);
          },
          fail: (failure) {
            if (!isClosed) _navigator.showError(failure.displayableError());
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(resolveResult: result));
        });
  }

  void _openDestination(LaunchDestination destination) {
    switch (destination.type) {
      case LaunchDestinationType.firstOpen:
        _navigator.openFirstOpen();
        return;
      case LaunchDestinationType.auth:
        _navigator.openAuth();
        return;
      case LaunchDestinationType.onboarding:
        _navigator.openOnboarding(subject: destination.subject);
        return;
      case LaunchDestinationType.home:
        _navigator.openHome();
        return;
    }
  }
}
