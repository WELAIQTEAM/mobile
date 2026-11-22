import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/profile/presentation/profile_failure_displayable_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/auth/domain/use_cases/sign_out_use_case.dart';
import 'package:fitai/features/profile/domain/use_cases/get_profile_use_case.dart';
import 'package:fitai/features/profile/profile/profile_navigator.dart';
import 'package:fitai/features/profile/profile/profile_presentation_view_state.dart';

class ProfileViewModel extends AppCubit<ProfileViewState> {
  ProfileViewModel(super.initialState, this._navigator, this._getProfileUseCase, this._signOutUseCase);

  final ProfileNavigator _navigator;
  final GetProfileUseCase _getProfileUseCase;
  final SignOutUseCase _signOutUseCase;
  ProfilePresentationViewState get _current => state as ProfilePresentationViewState;

  @override
  void onInit() => load();

  Future<void> signOut() async {
    if (state.isSigningOut) return;
    try {
      await _signOutUseCase
          .execute()
          .doOn(
            success: (_) {
              if (!isClosed) _navigator.openAuth();
            },
            fail: (failure) {
              if (!isClosed) _navigator.showError(failure.displayableError());
            },
          )
          .observeStatusChanges((result) {
            if (!isClosed) emit(_current.copyWith(signOutResult: result));
          });
    } catch (_) {
      if (!isClosed) _navigator.showError(const DisplayableError(message: 'Не удалось выйти. Попробуйте ещё раз.'));
    }
  }

  Future<void> load() async {
    emit(_current.copyWith(isLoading: true, hasError: false));
    final result = await _getProfileUseCase.execute();
    if (isClosed) return;
    final error = result.getFailure();
    if (error != null) {
      final cancelled = error.error.type == ApiErrorType.cancelled;
      emit(_current.copyWith(isLoading: false, hasError: !cancelled));
      if (!cancelled) _navigator.showError(error.displayableError());
      return;
    }
    emit(_current.copyWith(profile: result.getSuccess(), isLoading: false));
  }
}
