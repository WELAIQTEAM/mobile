import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';
import 'package:fitai/features/auth/domain/use_cases/sign_out_use_case.dart';
import 'package:fitai/features/auth/presentation/sign_out_failure_displayable_error.dart';
import 'package:fitai/features/home/domain/repositories/program_repository.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/profile/data/profile_units_store.dart';
import 'package:fitai/features/profile/domain/use_cases/get_profile_use_case.dart';
import 'package:fitai/features/profile/presentation/profile_failure_displayable_error.dart';
import 'package:fitai/features/profile/profile/profile_navigator.dart';
import 'package:fitai/features/profile/profile/profile_presentation_view_state.dart';
import 'package:fitai/features/profile/settings/profile_settings_initial_params.dart';
import 'package:fitai/features/progress/domain/use_cases/calculate_progress_statistics_use_case.dart';

class ProfileViewModel extends AppCubit<ProfileViewState> with SubscriptionsMixin<ProfileViewState> {
  ProfileViewModel(
    super.initialState,
    this._navigator,
    this._getProfileUseCase,
    this._signOutUseCase,
    this._authRepository,
    this._loadWorkoutHistoryUseCase,
    this._programRepository,
    this._calculateStatisticsUseCase, [
    this._unitsStore,
  ]);
  final ProfileNavigator _navigator;
  final GetProfileUseCase _getProfileUseCase;
  final SignOutUseCase _signOutUseCase;
  final AuthRepository _authRepository;
  final LoadWorkoutHistoryUseCase _loadWorkoutHistoryUseCase;
  final ProgramRepository _programRepository;
  final CalculateProgressStatisticsUseCase _calculateStatisticsUseCase;
  final ProfileUnitsStore? _unitsStore;
  int _generation = 0;

  ProfilePresentationViewState get _current => state as ProfilePresentationViewState;

  @override
  void onInit() {
    final store = _unitsStore;
    if (store != null) this << store.changes.listen((units) => emit(_current.copyWith(units: units)));
    load();
  }

  void openSettings(ProfileSection section, [TrainingProgram? selected]) => _navigator.openSettings(
    ProfileSettingsInitialParams(
      section,
      name: state.identity?.name,
      photo: state.identity?.photo,
      profile: state.profile,
      program: section == ProfileSection.program
          ? state.programs.mapResult((items) => selected ?? items?.firstOrNull)
          : const FutureResult.empty(),
    ),
  );
  Future<void> requestSignOut() async {
    if (await _navigator.confirmSignOut() == true) await safeCall(this)?.signOut();
  }

  Future<void> signOut() async {
    if (state.isSigningOut) return;
    try {
      await _signOutUseCase
          .execute()
          .doOn(
            success: (_) => safeCall(_navigator)?.openWelcome(),
            fail: (failure) {
              if (failure.localSessionEnded) {
                safeCall(_navigator)?.openWelcome(afterSignOutError: failure.displayableError());
              } else {
                safeCall(_navigator)?.showError(failure.displayableError());
              }
            },
          )
          .observeStatusChanges((result) => safeEmit(_current.copyWith(signOutResult: result)));
    } catch (_) {
      safeCall(_navigator)?.showError(const DisplayableError(message: 'Не удалось выйти. Попробуйте ещё раз.'));
    }
  }

  bool _isCurrent(int generation) => safeCall(_generation) == generation;

  Future<void> load() async {
    final generation = ++_generation;
    emit(_current.copyWith(isLoading: true, hasError: false, units: _unitsStore?.read()));
    try {
      await Future.wait([
        _loadPrograms(generation),
        _loadProfile(generation),
        _loadIdentity(generation),
        _loadStatistics(generation, DateTime.now()),
      ]);
    } finally {
      if (_isCurrent(generation)) emit(_current.copyWith(isLoading: false));
    }
  }

  Future<void> _loadPrograms(int generation) async {
    await _programRepository.list().doOn(
      success: (programs) {
        if (!_isCurrent(generation)) return;
        final visible = [
          ...programs.where((program) => program.status == 'active'),
        ];
        emit(_current.copyWith(programs: FutureResult.success(List.unmodifiable(visible))));
      },
      fail: (failure) {
        if (!_isCurrent(generation) || failure.error.type == ApiErrorType.cancelled) return;
        final programs = state.programs.result == null
            ? const FutureResult<List<TrainingProgram>>.rejected(null)
            : state.programs;
        emit(_current.copyWith(hasError: true, programs: programs));
      },
    );
  }

  Future<void> _loadProfile(int generation) async {
    await _getProfileUseCase.execute().doOn(
      success: (profile) {
        if (_isCurrent(generation)) emit(_current.copyWith(profile: profile));
      },
      fail: (failure) {
        if (!_isCurrent(generation) || failure.error.type == ApiErrorType.cancelled) return;
        emit(_current.copyWith(hasError: true));
        _navigator.showError(failure.displayableError());
      },
    );
  }

  Future<void> _loadIdentity(int generation) async {
    final identity = await _authRepository.profileIdentity();
    if (_isCurrent(generation)) emit(_current.copyWith(identity: identity.getSuccess()));
  }

  Future<void> _loadStatistics(int generation, DateTime end) async {
    await _loadWorkoutHistoryUseCase
        .loadRange(0, end.millisecondsSinceEpoch)
        .doOn(
          success: (history) {
            if (!_isCurrent(generation)) return;
            final stats = _calculateStatisticsUseCase.allTime(history, end);
            final duration = history.fold(Duration.zero, (sum, workout) => sum + workout.duration);
            emit(
              _current.copyWith(
                stats: (
                  workouts: stats.workouts,
                  streak: stats.streak,
                  records: stats.records,
                  hours: duration.inHours,
                ),
              ),
            );
          },
          fail: (failure) {
            if (_isCurrent(generation) && failure.error.type != ApiErrorType.cancelled) {
              emit(_current.copyWith(hasError: true));
            }
          },
        );
  }
}
