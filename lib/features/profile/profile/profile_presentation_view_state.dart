import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';
import 'package:dartz/dartz.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/auth/domain/model/failures/sign_out_failure.dart';
import 'package:fitai/features/profile/domain/model/user_profile.dart';
import 'package:fitai/features/profile/profile/profile_initial_params.dart';

typedef ProfileLifetimeStats = ({int workouts, int streak, int records, int hours});

abstract class ProfileViewState {
  FutureResult<TrainingProgram> get program;
  ProfileIdentity? get identity;
  ProfileLifetimeStats? get stats;
  UserProfile? get profile;
  bool get isLoading;
  bool get hasError;
  bool get isSigningOut;
}

class ProfilePresentationViewState implements ProfileViewState {
  const ProfilePresentationViewState({
    this.profile,
    this.program = const FutureResult.empty(),
    this.identity,
    this.stats,
    this.isLoading = true,
    this.hasError = false,
    this.signOutResult = const FutureResult.empty(),
  });

  factory ProfilePresentationViewState.initial(ProfileInitialParams params) => const ProfilePresentationViewState();

  @override
  final UserProfile? profile;
  @override
  final FutureResult<TrainingProgram> program;
  @override
  final ProfileIdentity? identity;
  @override
  final ProfileLifetimeStats? stats;
  @override
  final bool isLoading;
  @override
  final bool hasError;
  final FutureResult<Either<SignOutFailure, Unit>> signOutResult;

  @override
  bool get isSigningOut => signOutResult.isPending;

  ProfilePresentationViewState copyWith({
    UserProfile? profile,
    FutureResult<TrainingProgram>? program,
    ProfileIdentity? identity,
    ProfileLifetimeStats? stats,
    bool? isLoading,
    bool? hasError,
    FutureResult<Either<SignOutFailure, Unit>>? signOutResult,
  }) => ProfilePresentationViewState(
    profile: profile ?? this.profile,
    program: program ?? this.program,
    identity: identity ?? this.identity,
    stats: stats ?? this.stats,
    isLoading: isLoading ?? this.isLoading,
    hasError: hasError ?? this.hasError,
    signOutResult: signOutResult ?? this.signOutResult,
  );
}
