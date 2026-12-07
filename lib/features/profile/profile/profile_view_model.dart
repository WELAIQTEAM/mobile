import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/profile/data/profile_units_store.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/home/data/programs_api.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/profile/settings/profile_settings_initial_params.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/progress/progress/progress_statistics.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/profile/presentation/profile_failure_displayable_error.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/bloc_extensions.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/auth/domain/use_cases/sign_out_use_case.dart';
import 'package:fitai/features/auth/presentation/sign_out_failure_displayable_error.dart';
import 'package:fitai/features/profile/domain/use_cases/get_profile_use_case.dart';
import 'package:fitai/features/profile/profile/profile_navigator.dart';
import 'package:fitai/features/profile/profile/profile_presentation_view_state.dart';

class ProfileViewModel extends AppCubit<ProfileViewState> with SubscriptionsMixin<ProfileViewState> {
  ProfileViewModel(
    super.initialState,
    this._navigator,
    this._getProfileUseCase,
    this._signOutUseCase,
    this._authRepository,
    this._loadWorkoutHistoryUseCase,
    this._programsApi, [
    this._unitsStore,
  ]);
  final ProfileUnitsStore? _unitsStore;

  final ProgramsApi _programsApi;
  final AuthRepository _authRepository;
  final LoadWorkoutHistoryUseCase _loadWorkoutHistoryUseCase;
  int _generation = 0;
  final ProfileNavigator _navigator;
  final GetProfileUseCase _getProfileUseCase;
  final SignOutUseCase _signOutUseCase;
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
    if (await _navigator.confirmSignOut() == true && !isClosed) await signOut();
  }

  Future<void> signOut() async {
    if (state.isSigningOut) return;
    try {
      await _signOutUseCase
          .execute()
          .doOn(
            success: (_) {
              if (!isClosed) _navigator.openWelcome();
            },
            fail: (failure) {
              if (isClosed) return;
              if (failure.localSessionEnded) {
                _navigator.openWelcome(afterSignOutError: failure.displayableError());
              } else {
                _navigator.showError(failure.displayableError());
              }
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
    final generation = ++_generation;
    final end = DateTime.now();
    bool active() => !isClosed && generation == _generation;
    emit(_current.copyWith(isLoading: true, hasError: false, units: _unitsStore?.read()));
    await Future.wait([
      _programsApi.list().doOn(
        success: (programs) {
          if (!active()) return;
          emit(
            _current.copyWith(
              programs: FutureResult.success(
                List.unmodifiable([
                  ...programs.where((p) => p.status == 'active'),
                  ...programs.where((p) => p.status == 'scheduled'),
                ]),
              ),
            ),
          );
        },
        fail: (failure) {
          if (!active() || failure.type == ApiErrorType.cancelled) return;
          emit(
            _current.copyWith(
              hasError: true,
              programs: state.programs.result == null ? const FutureResult.rejected(null) : state.programs,
            ),
          );
        },
      ),
      _getProfileUseCase.execute().doOn(
        success: (profile) {
          if (active()) emit(_current.copyWith(profile: profile));
        },
        fail: (failure) {
          if (active() && failure.error.type != ApiErrorType.cancelled) {
            emit(_current.copyWith(hasError: true));
            _navigator.showError(failure.displayableError());
          }
        },
      ),
      _authRepository.profileIdentity().then((result) {
        if (active()) emit(_current.copyWith(identity: result.getSuccess()));
      }),
      _loadWorkoutHistoryUseCase
          .loadRange(0, end.millisecondsSinceEpoch)
          .doOn(
            success: (history) {
              if (!active()) return;
              final stats = ProgressStatistics.allTime(history, end);
              final duration = history.fold(Duration.zero, (sum, w) => sum + w.duration);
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
              if (active() && failure.error.type != ApiErrorType.cancelled) emit(_current.copyWith(hasError: true));
            },
          ),
    ]).whenComplete(() {
      if (active()) emit(_current.copyWith(isLoading: false));
    });
  }
}
