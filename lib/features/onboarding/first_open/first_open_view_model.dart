import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/onboarding/first_open/first_open_navigator.dart';
import 'package:fitai/features/onboarding/first_open/first_open_presentation_view_state.dart';
import 'package:fitai/features/auth/domain/use_cases/sign_in_use_case.dart';
import 'package:fitai/features/auth/presentation/auth_failure_displayable_error.dart';

class FirstOpenViewModel extends AppCubit<FirstOpenViewState> {
  FirstOpenViewModel(super.initialState, this._navigator, this._signInUseCase);

  final FirstOpenNavigator _navigator;
  final SignInUseCase _signInUseCase;

  FirstOpenPresentationViewState get _current => state as FirstOpenPresentationViewState;

  Future<void> signIn() => _authenticate(register: false);

  Future<void> register() => _authenticate(register: true);

  Future<void> _authenticate({required bool register}) async {
    if (_current.isLoading) return;
    await _signInUseCase
        .execute(register: register)
        .doOn(
          success: (destination) {
            if (isClosed) return;
            if (destination.hasProfile) {
              _navigator.openHome();
            } else {
              _navigator.openOnboarding(subject: destination.subject);
            }
          },
          fail: (failure) {
            if (!isClosed) _navigator.showError(failure.displayableError());
          },
        )
        .observeStatusChanges((result) {
          if (!isClosed) emit(_current.copyWith(authResult: result));
        });
  }
}
