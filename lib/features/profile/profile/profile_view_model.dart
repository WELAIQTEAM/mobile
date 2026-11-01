import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/profile/domain/use_cases/get_profile_use_case.dart';
import 'package:fitai/features/profile/profile/profile_navigator.dart';
import 'package:fitai/features/profile/profile/profile_presentation_view_state.dart';

class ProfileViewModel extends AppCubit<ProfileViewState> {
  ProfileViewModel(super.initialState, this._navigator, this._getProfile);

  final ProfileNavigator _navigator;
  final GetProfileUseCase _getProfile;
  ProfilePresentationViewState get _current => state as ProfilePresentationViewState;

  @override
  void onInit() => load();

  Future<void> load() async {
    emit(_current.copyWith(isLoading: true, hasError: false));
    final result = await _getProfile.execute();
    if (isClosed) return;
    final error = result.getFailure();
    if (error != null) {
      emit(_current.copyWith(isLoading: false, hasError: true));
      _navigator.showError(error.displayableError());
      return;
    }
    emit(_current.copyWith(profile: result.getSuccess(), isLoading: false));
  }
}
