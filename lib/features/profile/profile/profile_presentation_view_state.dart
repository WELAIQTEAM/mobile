import 'package:fitai/features/profile/domain/model/user_profile.dart';
import 'package:fitai/features/profile/profile/profile_initial_params.dart';

abstract class ProfileViewState {
  UserProfile? get profile;
  bool get isLoading;
  bool get hasError;
}

class ProfilePresentationViewState implements ProfileViewState {
  const ProfilePresentationViewState({this.profile, this.isLoading = true, this.hasError = false});

  factory ProfilePresentationViewState.initial(ProfileInitialParams params) => const ProfilePresentationViewState();

  @override
  final UserProfile? profile;
  @override
  final bool isLoading;
  @override
  final bool hasError;

  ProfilePresentationViewState copyWith({UserProfile? profile, bool? isLoading, bool? hasError}) =>
      ProfilePresentationViewState(
        profile: profile ?? this.profile,
        isLoading: isLoading ?? this.isLoading,
        hasError: hasError ?? this.hasError,
      );
}
