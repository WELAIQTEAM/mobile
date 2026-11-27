import 'dart:async';
import 'package:fitai/features/auth/auth_entry/auth_entry_initial_params.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/auth/auth_entry/auth_entry_navigator.dart';
import 'package:fitai/features/auth/auth_entry/auth_entry_presentation_view_state.dart';
import 'package:fitai/features/auth/domain/use_cases/sign_in_use_case.dart';
import 'package:fitai/features/auth/presentation/auth_failure_displayable_error.dart';

class AuthEntryViewModel extends AppCubit<AuthEntryViewState> {
  AuthEntryViewModel(super.initialState, this._navigator, this._signIn, {this.initialAction});

  final AuthEntryAction? initialAction;

  @override
  void onInit() {
    if (initialAction != null) unawaited(_authenticate(register: initialAction == AuthEntryAction.register));
  }

  final AuthEntryNavigator _navigator;
  final SignInUseCase _signIn;

  AuthEntryPresentationViewState get _current => state as AuthEntryPresentationViewState;

  Future<void> signIn() => _authenticate(register: false);

  Future<void> register() => _authenticate(register: true);

  Future<void> _authenticate({required bool register}) async {
    if (_current.isLoading) return;
    await _signIn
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
