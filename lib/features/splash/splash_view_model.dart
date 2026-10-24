import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/splash/domain/model/launch_destination.dart';
import 'package:fitai/features/splash/domain/use_cases/resolve_launch_destination_use_case.dart';
import 'package:fitai/features/splash/splash_navigator.dart';
import 'package:fitai/features/splash/splash_presentation_view_state.dart';
import 'package:fitai/features/splash/presentation/resolve_launch_failure_displayable_error.dart';

class SplashViewModel extends AppCubit<SplashViewState> {
  SplashViewModel(super.initialState, this._navigator, this._resolveLaunch);

  final SplashNavigator _navigator;
  final ResolveLaunchDestinationUseCase _resolveLaunch;

  SplashPresentationViewState get _current =>
      state as SplashPresentationViewState;

  @override
  void onInit() => resolveDestination();

  Future<void> resolveDestination() async {
    await _resolveLaunch
        .execute()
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
