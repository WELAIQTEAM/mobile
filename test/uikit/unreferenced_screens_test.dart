// Capture-only inventory for production screens without a current design frame.
import 'dart:convert';

import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/catalog/domain/model/catalog.dart';
import 'package:fitai/features/onboarding/domain/model/onboarding_answers.dart';
import 'package:fitai/features/profile/domain/model/user_profile.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/router.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'local_uikit_goldens.dart';
import 'package:fitai/features/splash/splash_initial_params.dart';
import 'package:fitai/features/splash/splash_presentation_view_state.dart';
import 'package:fitai/features/splash/splash_view_model.dart';
import 'package:fitai/features/splash/splash_page.dart';
import 'package:fitai/features/auth/auth_entry/auth_entry_initial_params.dart';
import 'package:fitai/features/auth/auth_entry/auth_entry_presentation_view_state.dart';
import 'package:fitai/features/auth/auth_entry/auth_entry_view_model.dart';
import 'package:fitai/features/auth/auth_entry/auth_entry_page.dart';
import 'package:fitai/features/onboarding/first_open/first_open_initial_params.dart';
import 'package:fitai/features/onboarding/first_open/first_open_presentation_view_state.dart';
import 'package:fitai/features/onboarding/first_open/first_open_view_model.dart';
import 'package:fitai/features/onboarding/first_open/first_open_page.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_initial_params.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_presentation_view_state.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_view_model.dart';
import 'package:fitai/features/onboarding/onboarding/onboarding_page.dart';
import 'package:fitai/features/profile/profile/profile_initial_params.dart';
import 'package:fitai/features/profile/profile/profile_presentation_view_state.dart';
import 'package:fitai/features/profile/profile/profile_view_model.dart';
import 'package:fitai/features/profile/profile/profile_page.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_initial_params.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_presentation_view_state.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_view_model.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_page.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_view_model.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_page.dart';

abstract class _StaticState<S> extends AppCubit<S> {
  _StaticState(super.initialState);
  // Only paging notifications may fire during capture. No backend operations run.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Splash extends _StaticState<SplashViewState> implements SplashViewModel {
  _Splash(super.state);
}

class _AuthEntry extends _StaticState<AuthEntryViewState> implements AuthEntryViewModel {
  _AuthEntry(super.state);
}

class _FirstOpen extends _StaticState<FirstOpenViewState> implements FirstOpenViewModel {
  _FirstOpen(super.state);
  @override
  Future<void> onStepChanged(int step) async {}
}

class _Onboarding extends _StaticState<OnboardingViewState> implements OnboardingViewModel {
  _Onboarding(super.state);
  @override
  void onNext() {}
  @override
  void onBack() {}
}

class _Profile extends _StaticState<ProfileViewState> implements ProfileViewModel {
  _Profile(super.state);
}

class _RestDuration extends _StaticState<RestDurationViewState> implements RestDurationViewModel {
  _RestDuration(super.state);
}

class _WorkoutReplaceExercise extends _StaticState<WorkoutReplaceExerciseViewState>
    implements WorkoutReplaceExerciseViewModel {
  _WorkoutReplaceExercise(super.state);
}

void main() {
  // Without a Figma reference, ordinary comparison would evaluate the wrong file.
  final enabled = const bool.fromEnvironment('UIKIT_GOLDENS') && autoUpdateGoldenFiles;
  if (enabled) TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    if (!enabled) return;
    final fonts = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final entry in fonts.cast<Map>()) {
      final loader = FontLoader(entry['family'] as String);
      for (final font in (entry['fonts'] as List).cast<Map>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  });

  void scene<VM extends Object, P extends Object>(
    String name,
    Widget page,
    P params,
    VM Function() create, {
    int slide = 0,
    bool sheet = false,
    bool profile = false,
    bool scroll = false,
  }) {
    testWidgets(name, (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 852);
      tester.view.padding = const FakeViewPadding(top: 44, bottom: 34);
      addTearDown(tester.view.reset);
      getIt.registerFactoryParam<VM, P, dynamic>((_, _) => create());
      addTearDown(() => getIt.unregister<VM>());
      Widget capture(BuildContext context, Widget? child) => RepaintBoundary(key: const Key('screen'), child: child!);
      if (profile) {
        final router = createAppRouter()..go('/profile');
        addTearDown(router.dispose);
        await tester.pumpWidget(
          MaterialApp.router(
            debugShowCheckedModeBanner: false,
            routerConfig: router,
            theme: fitTheme(),
            builder: capture,
          ),
        );
      } else {
        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: fitTheme(),
            builder: capture,
            home: sheet ? const Scaffold(body: SizedBox(key: Key('backdrop'))) : page,
          ),
        );
      }
      if (sheet) {
        final ctx = tester.element(find.byKey(const Key('backdrop')));
        showUiKitModalBottomSheet<void>(
          context: ctx,
          builder: (_) => page,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
        );
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 450));
      if (slide != 0) {
        tester.widget<PageView>(find.byType(PageView)).controller!.jumpToPage(slide);
        await tester.pump();
      }
      if (scroll) {
        await tester.ensureVisible(find.byType(OutlinedButton).last);
        await tester.pump();
      }
      await expectUIKitGolden(find.byKey(const Key('screen')), name, folder: 'pages/${page.runtimeType}');
    }, skip: !enabled);
  }

  const splash = SplashInitialParams();
  for (final retry in [false, true]) {
    final state = SplashPresentationViewState.initial(splash);
    scene<SplashViewModel, SplashInitialParams>(
      'splash_${retry ? 'retry' : 'loading'}',
      const SplashPage(initialParams: splash),
      splash,
      () => _Splash(retry ? state.copyWith(resolveResult: const FutureResult.rejected(null)) : state),
    );
  }
  const auth = AuthEntryInitialParams();
  for (final busy in [false, true]) {
    final state = AuthEntryPresentationViewState.initial(auth, 'fitai-demo');
    scene<AuthEntryViewModel, AuthEntryInitialParams>(
      'auth_${busy ? 'opening' : 'ready'}',
      const AuthEntryPage(initialParams: auth),
      auth,
      () => _AuthEntry(busy ? state.copyWith(authResult: const FutureResult.pending()) : state),
    );
  }
  const first = FirstOpenInitialParams();
  for (final (step, busy) in [(0, false), (1, false), (2, false), (2, true)]) {
    final state = FirstOpenPresentationViewState.initial(
      first,
    ).copyWith(step: step, completionResult: busy ? const FutureResult.pending() : null);
    scene<FirstOpenViewModel, FirstOpenInitialParams>(
      'first_open_${step + 1}${busy ? '_opening' : ''}',
      const FirstOpenPage(initialParams: first),
      first,
      () => _FirstOpen(state),
      slide: step,
    );
  }
  const onboarding = OnboardingInitialParams();
  for (final (name, step, answers, saving) in [
    ('about', 0, const OnboardingAnswers(), false),
    ('about_female', 0, const OnboardingAnswers(gender: 'female'), false),
    ('strength_unknown', 1, const OnboardingAnswers(), false),
    ('strength_entered', 1, const OnboardingAnswers(pushUps: 10, benchPressKg: 45, squatKg: 60), false),
    ('saving', 1, const OnboardingAnswers(pushUps: 10), true),
  ]) {
    final state = OnboardingPresentationViewState.initial(
      onboarding,
    ).copyWith(step: step, answers: answers, saveResult: saving ? const FutureResult.pending() : null);
    scene<OnboardingViewModel, OnboardingInitialParams>(
      'onboarding_$name',
      const OnboardingPage(initialParams: onboarding),
      onboarding,
      () => _Onboarding(state),
      slide: step,
    );
  }
  const profile = ProfileInitialParams();
  const person = UserProfile(
    id: 'demo',
    gender: 'male',
    weightKg: 78,
    maxPushUps: 10,
    benchPressKg: null,
    squatKg: null,
  );
  for (final name in ['loading', 'retry', 'ready', 'signing_out']) {
    final state = ProfilePresentationViewState(
      profile: name == 'ready' || name == 'signing_out' ? person : null,
      isLoading: name == 'loading',
      hasError: name == 'retry',
      signOutResult: name == 'signing_out' ? const FutureResult.pending() : const FutureResult.empty(),
    );
    scene<ProfileViewModel, ProfileInitialParams>(
      'profile_$name',
      const ProfilePage(initialParams: profile),
      profile,
      () => _Profile(state),
      profile: true,
      scroll: name == 'signing_out',
    );
  }
  for (final seconds in [0, 90, 97]) {
    final params = RestDurationInitialParams(
      exerciseName: 'Goblet squat',
      initialDuration: Duration(seconds: seconds),
    );
    scene<RestDurationViewModel, RestDurationInitialParams>(
      'rest_duration_$seconds',
      RestDurationPage(initialParams: params),
      params,
      () => _RestDuration(RestDurationPresentationViewState.initial(params)),
      sheet: true,
    );
  }
  const item = WorkoutExercise(
    PlannedExercise(id: 'planned', exerciseId: 'squat', position: 0, sets: []),
    Exercise(id: 'squat', name: 'Goblet squat', measurementType: 'reps', categoryId: 0, muscles: []),
  );
  const replace = WorkoutReplaceExerciseInitialParams(workoutId: 'workout', exercise: item);
  for (final name in ['loading', 'retry', 'empty', 'alternatives', 'selected', 'saving']) {
    final state = WorkoutReplaceExercisePresentationViewState(
      exercise: item,
      isLoading: name == 'loading',
      hasError: name == 'retry',
      alternatives: ['alternatives', 'selected', 'saving'].contains(name)
          ? const [CatalogExerciseAlternative(id: 'leg', name: 'Leg press', measurementType: 'reps', position: 0)]
          : const [],
      selectedId: name == 'selected' || name == 'saving' ? 'leg' : null,
      saveResult: name == 'saving' ? const FutureResult.pending() : const FutureResult.empty(),
    );
    scene<WorkoutReplaceExerciseViewModel, WorkoutReplaceExerciseInitialParams>(
      'replace_$name',
      const WorkoutReplaceExercisePage(initialParams: replace),
      replace,
      () => _WorkoutReplaceExercise(state),
      sheet: true,
    );
  }
}
