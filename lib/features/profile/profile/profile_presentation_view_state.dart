import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/auth/domain/model/failures/sign_out_failure.dart';
import 'package:fitai/features/profile/domain/model/user_profile.dart';
import 'package:fitai/features/profile/profile/profile_initial_params.dart';

abstract class ProfileViewState {
  UserProfile? get profile;
  bool get isLoading;
  bool get hasError;
  bool get isSigningOut;
}

class ProfilePresentationViewState implements ProfileViewState {
  const ProfilePresentationViewState({
    this.profile,
    this.isLoading = true,
    this.hasError = false,
    this.signOutResult = const FutureResult.empty(),
  });

  factory ProfilePresentationViewState.initial(ProfileInitialParams params) => const ProfilePresentationViewState();

  @override
  final UserProfile? profile;
  @override
  final bool isLoading;
  @override
  final bool hasError;
  final FutureResult<Either<SignOutFailure, Unit>> signOutResult;

  @override
  bool get isSigningOut => signOutResult.isPending;

  ProfilePresentationViewState copyWith({
    UserProfile? profile,
    bool? isLoading,
    bool? hasError,
    FutureResult<Either<SignOutFailure, Unit>>? signOutResult,
  }) => ProfilePresentationViewState(
    profile: profile ?? this.profile,
    isLoading: isLoading ?? this.isLoading,
    hasError: hasError ?? this.hasError,
    signOutResult: signOutResult ?? this.signOutResult,
  );
}
