import 'package:fitai/features/progress/domain/use_cases/calculate_progress_statistics_use_case.dart';
import 'package:fitai/features/home/domain/model/failures/list_programs_failure.dart';
import 'package:fitai/features/auth/domain/model/failures/get_profile_identity_failure.dart';
import 'package:fitai/features/profile/data/profile_units_store.dart';
import 'package:fitai/features/profile/domain/model/profile_units.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fitai/features/home/domain/repositories/program_repository.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/profile/profile/profile_page.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/profile/dependency_injection/feature_component.dart' as profile;
import 'package:fitai/features/profile/settings/profile_settings_initial_params.dart';
import 'package:fitai/router.dart';
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:fitai/features/auth/domain/model/failures/sign_out_failure.dart';
import 'package:fitai/features/auth/domain/repositories/auth_repository.dart';
import 'package:fitai/features/auth/domain/use_cases/sign_out_use_case.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/profile/domain/model/failures/get_profile_failure.dart';
import 'package:fitai/features/profile/domain/model/user_profile.dart';
import 'package:fitai/features/profile/domain/use_cases/get_profile_use_case.dart';
import 'package:fitai/features/profile/profile/profile_navigator.dart';
import 'package:fitai/features/profile/profile/profile_presentation_view_state.dart';
import 'package:fitai/features/profile/profile/profile_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _Profile extends Fake implements GetProfileUseCase {
  @override
  Future<Either<GetProfileFailure, UserProfile>> execute() async => right(
    const UserProfile(id: 'test', gender: 'm', weightKg: 72, maxPushUps: null, benchPressKg: null, squatKg: null),
  );
}

class _Auth extends Fake implements AuthRepository {
  final signOutResult = Completer<Either<SignOutFailure, Unit>>();
  int calls = 0;
  @override
  Future<Either<GetProfileIdentityFailure, ProfileIdentity?>> profileIdentity() async =>
      right((name: 'Sam', photo: null));
  @override
  Future<Either<SignOutFailure, Unit>> signOut() {
    calls++;
    return signOutResult.future;
  }
}

class _History extends Fake implements LoadWorkoutHistoryUseCase {
  @override
  Future<Either<LoadWorkoutHistoryFailure, List<WorkoutHistory>>> loadRange(int start, int end) async {
    final finished = DateTime.fromMillisecondsSinceEpoch(end);
    return right([
      WorkoutHistory(
        templateId: 't',
        id: 's',
        title: 'Workout',
        startedAt: finished.subtract(const Duration(hours: 2)),
        finishedAt: finished,
        exercises: [],
      ),
    ]);
  }
}

class _Programs extends Fake implements ProgramRepository {
  List<TrainingProgram> items = [
    TrainingProgram(
      id: 'plan',
      title: 'Strength',
      status: 'active',
      startDate: DateTime(2026),
      durationWeeks: 8,
      currentWeek: 2,
      phases: [],
      counts: (total: 0, finished: 0),
    ),
  ];

  @override
  Future<Either<ListProgramsFailure, List<TrainingProgram>>> list({String? status}) async => right(items);
}

class _Navigator extends Fake implements ProfileNavigator {
  int opened = 0;
  DisplayableError? error;
  @override
  void showError(DisplayableError value) => error = value;
  @override
  void openWelcome({DisplayableError? afterSignOutError}) {
    error = afterSignOutError;
    opened++;
  }
}

void main() {
  test('Profile loads the signed-in identity and lifetime totals, and signs out once', () async {
    final auth = _Auth(), navigator = _Navigator();
    final programs = _Programs();
    final vm = ProfileViewModel(
      const ProfilePresentationViewState(),
      navigator,
      _Profile(),
      SignOutUseCase(auth),
      auth,
      _History(),
      programs,
      const CalculateProgressStatisticsUseCase(),
    );
    addTearDown(vm.close);
    await vm.load();
    expect(vm.state.identity?.name, 'Sam');
    expect(vm.state.profile?.weightKg, 72);
    expect(vm.state.stats, (workouts: 1, streak: 1, records: 0, hours: 2));
    expect(vm.state.isLoading, isFalse);
    expect(vm.state.programs.result?.firstOrNull?.title, 'Strength');
    expect(vm.state.programs.result?.firstOrNull?.currentWeek, 2);
    TrainingProgram plan(String id, String status) => TrainingProgram(
      id: id,
      title: id,
      status: status,
      startDate: DateTime(2027),
      durationWeeks: 4,
      phases: const [],
      counts: (total: 12, finished: 0),
    );
    programs.items = [...programs.items, plan('next', 'active'), plan('older', 'draft'), plan('later', 'active')];
    await vm.load();
    expect(vm.state.programs.result!.map((p) => p.id), ['plan', 'next', 'later']);
    programs.items = [];
    await vm.load();
    expect(vm.state.programs.isFulfilled, isTrue);
    expect(vm.state.programs.result, isEmpty);
    final pending = vm.signOut();
    await vm.signOut();
    expect(auth.calls, 1);
    auth.signOutResult.complete(right(unit));
    await pending;
    expect(navigator.opened, 1);
  });
  for (final failure in [
    const SignOutFailure(),
    const SignOutFailure.browserCancelled(),
    const SignOutFailure.browserFailed(),
  ]) {
    test('Sign out handles ${failure.type.name}', () async {
      final auth = _Auth(), navigator = _Navigator();
      var sessionCleared = false;
      final vm = ProfileViewModel(
        const ProfilePresentationViewState(),
        navigator,
        _Profile(),
        SignOutUseCase(auth, () => sessionCleared = true),
        auth,
        _History(),
        _Programs(),
        const CalculateProgressStatisticsUseCase(),
      );
      addTearDown(vm.close);
      auth.signOutResult.complete(left(failure));
      await vm.signOut();
      expect(sessionCleared, failure.type != SignOutFailureType.unknown);
      expect(navigator.opened, sessionCleared ? 1 : 0);
      expect(navigator.error?.cancelled, failure.type == SignOutFailureType.browserCancelled);
      expect(vm.state.isSigningOut, isFalse);
    });
  }

  testWidgets('Profile links open each supplied screen and confirmation', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 1500);
    addTearDown(tester.view.reset);
    final router = createAppRouter(), auth = _Auth();
    getIt.pushNewScope();
    addTearDown(getIt.popScope);
    addTearDown(router.dispose);
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    getIt
      ..registerSingleton<SharedPreferences>(preferences)
      ..registerSingleton<ProgramRepository>(
        _Programs()
          ..items.add(
            TrainingProgram(
              id: 'run',
              title: 'Run',
              status: 'active',
              startDate: DateTime(2027),
              durationWeeks: 4,
              phases: const [],
              counts: (total: 12, finished: 0),
            ),
          ),
      )
      ..registerSingleton<AppNavigator>(AppNavigator(router))
      ..registerSingleton<AuthRepository>(auth)
      ..registerSingleton<GetProfileUseCase>(_Profile())
      ..registerSingleton<SignOutUseCase>(SignOutUseCase(auth))
      ..registerSingleton<CalculateProgressStatisticsUseCase>(const CalculateProgressStatisticsUseCase())
      ..registerSingleton<LoadWorkoutHistoryUseCase>(_History());
    profile.configureDependencies();
    router.go(ProfileRoute.path);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    expect(find.text('MY PROGRAMS · 2'), findsOneWidget);
    expect(find.text('ACTIVE'), findsNWidgets(2));
    await tester.tap(find.text('Run'));
    await tester.pumpAndSettle();
    expect(find.text('RUN'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    for (final section in ProfileSection.values.where((section) => section != ProfileSection.agents)) {
      final entry = switch (section) {
        ProfileSection.edit => find.byWidgetPredicate(
          (widget) => widget is Semantics && widget.properties.label == 'Edit profile',
        ),
        ProfileSection.program => find.text('Strength'),
        _ => find.descendant(of: find.byType(ProfilePage), matching: find.text(section.title)),
      };
      expect(entry, findsOneWidget, reason: 'Profile entry for ${section.name}, route ${router.state.uri.path}');
      await tester.ensureVisible(entry);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, ProfileSettingsRoute.path(section.slug));
      if (section == ProfileSection.program) {
        expect(find.text('STRENGTH'), findsOneWidget);
        expect(find.text('02 / 8 WEEKS', findRichText: true), findsOneWidget);
      }
      if (section == ProfileSection.units) {
        for (final label in ['lb', 'ft', 'mi']) {
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
        }
        final units = ProfileUnitsStore(preferences).read();
        expect(units.summary, 'lb · ft');
        expect(units.label(ProfileUnit.distance), 'mi');
      }
      if (section == ProfileSection.privacy) {
        await tester.tap(find.text('Delete account'));
        await tester.pumpAndSettle();
        expect(find.text('DELETE ACCOUNT?'), findsOneWidget);
        final confirm = find.ancestor(of: find.text('DELETE ACCOUNT'), matching: find.byType(InkWell)).first;
        expect(tester.widget<InkWell>(confirm).onTap, isNull);
        await tester.tapAt(const Offset(10, 100));
        await tester.pumpAndSettle();
        expect(find.text('DELETE ACCOUNT?'), findsNothing);
        expect(router.state.uri.path, ProfileSettingsRoute.path('privacy'));
      }
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(router.state.uri.path, ProfileRoute.path);
      if (section == ProfileSection.units) {
        expect(find.text('lb · ft'), findsOneWidget);
        expect(find.text('159 lb'), findsOneWidget);
      }
    }
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('LOG OUT?'), findsOneWidget);
    await tester.tap(find.text('STAY LOGGED IN'));
    await tester.pumpAndSettle();
    expect(auth.calls, 0);
    expect(find.text('LOG OUT?'), findsNothing);
  });
}
