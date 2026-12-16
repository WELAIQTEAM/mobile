import 'package:fitai/features/ai_agents/ai_agents/ai_agents_initial_params.dart';
import 'package:fitai/features/ai_agents/ai_agents/ai_agents_page.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_initial_params.dart';
import 'package:fitai/features/ai_agents/agent_programs/agent_programs_page.dart';
import 'package:fitai/features/ai_agents/agent_program/agent_program_initial_params.dart';
import 'package:fitai/features/ai_agents/agent_program/agent_program_page.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_initial_params.dart';
import 'package:fitai/features/workouts/exercise_viewer/exercise_viewer_page.dart';
import 'package:fitai/features/journal/all_workouts/all_workouts_initial_params.dart';
import 'package:fitai/features/journal/all_workouts/all_workouts_page.dart';
import 'package:fitai/features/onboarding/agents/coach_visibility.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_page.dart';
import 'package:fitai/features/onboarding/agent_setup/agent_setup_initial_params.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_page.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_initial_params.dart';
import 'package:fitai/features/home/new_program/new_program_initial_params.dart';
import 'package:fitai/features/home/new_program/new_program_page.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_initial_params.dart';
import 'package:fitai/features/progress/all_exercises/all_exercises_page.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_initial_params.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_page.dart';
import 'package:flutter/widgets.dart';
import 'package:fitai/features/profile/settings/profile_settings_initial_params.dart';
import 'package:fitai/features/profile/settings/profile_settings_page.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_page.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';
import 'package:fitai/core/navigation/main_navigation_shell.dart';
import 'package:fitai/features/progress/progress/progress_initial_params.dart';
import 'package:fitai/features/progress/progress/progress_page.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_page.dart';
import 'package:fitai/features/profile/profile/profile_initial_params.dart';
import 'package:fitai/features/profile/profile/profile_page.dart';
import 'package:fitai/features/journal/list/workout_journal_initial_params.dart';
import 'package:fitai/features/journal/list/workout_journal_page.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';
import 'package:fitai/features/journal/details/workout_journal_details_page.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_initial_params.dart';
import 'package:fitai/features/workouts/workout_reorder/workout_reorder_page.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_initial_params.dart';
import 'package:fitai/features/workouts/workout_replace_exercise/workout_replace_exercise_page.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_initial_params.dart';
import 'package:fitai/features/workouts/rest_duration/rest_duration_page.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:go_router/go_router.dart';

import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/features/splash/splash_initial_params.dart';
import 'package:fitai/features/splash/splash_page.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/home/home/home_page.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_initial_params.dart';
import 'package:fitai/features/workouts/workout_overview/workout_overview_page.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout/workout_page.dart';
import 'package:fitai/features/onboarding/first_open/first_open_initial_params.dart';
import 'package:fitai/features/onboarding/first_open/first_open_page.dart';

GoRouter createAppRouter() => GoRouter(
  navigatorKey: rootNavigatorKey,
  observers: [coachRouteObserver],
  initialLocation: SplashRoute.path,
  routes: [
    GoRoute(
      path: SplashRoute.path,
      name: SplashRoute.name,
      builder: (context, state) => SplashPage(
        initialParams: SplashInitialParams.fromRouteExtra(state.extra),
      ),
    ),
    GoRoute(
      path: FirstOpenRoute.path,
      name: FirstOpenRoute.name,
      builder: (context, state) => FirstOpenPage(
        initialParams: FirstOpenInitialParams.fromRouteExtra(state.extra),
      ),
    ),
    GoRoute(
      path: AuthEntryRoute.path,
      name: AuthEntryRoute.name,
      redirect: (_, _) => FirstOpenRoute.path,
    ),
    GoRoute(
      path: CoachSelectionRoute.path,
      name: CoachSelectionRoute.name,
      builder: (_, state) => CoachSelectionPage(initialParams: CoachSelectionInitialParams.fromRouteExtra(state.extra)),
    ),
    GoRoute(
      path: AgentSetupRoute.path,
      name: AgentSetupRoute.name,
      builder: (_, state) {
        final params = AgentSetupInitialParams.fromRouteExtra(state.extra);
        return AgentSetupPage(key: ValueKey(params.assistant), initialParams: params);
      },
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) => MainNavigationShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: HomeRoute.path,
              name: HomeRoute.name,
              builder: (context, state) => HomePage(
                initialParams: HomeInitialParams.fromRouteExtra(state.extra),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: ProgressRoute.path,
              name: ProgressRoute.name,
              builder: (context, state) => ProgressPage(
                initialParams: ProgressInitialParams.fromRouteExtra(state.extra),
              ),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AiAgentsRoute.path,
              name: AiAgentsRoute.name,
              builder: (_, state) => AiAgentsPage(initialParams: AiAgentsInitialParams.fromRouteExtra(state.extra)),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: ProfileRoute.path,
              name: ProfileRoute.name,
              builder: (context, state) => ProfilePage(
                initialParams: ProfileInitialParams.fromRouteExtra(state.extra),
              ),
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AgentProgramsRoute.path,
      name: AgentProgramsRoute.name,
      builder: (_, state) => AgentProgramsPage(initialParams: AgentProgramsInitialParams.fromRouteExtra(state.extra)),
    ),
    GoRoute(
      path: AgentProgramRoute.path,
      name: AgentProgramRoute.name,
      builder: (_, state) => AgentProgramPage(initialParams: AgentProgramInitialParams.fromRouteExtra(state.extra)),
    ),
    GoRoute(
      path: NewProgramRoute.path,
      name: NewProgramRoute.name,
      builder: (_, state) => NewProgramPage(initialParams: NewProgramInitialParams.fromRouteExtra(state.extra)),
    ),
    GoRoute(
      path: AllWorkoutsRoute.path,
      name: AllWorkoutsRoute.name,
      builder: (_, state) => AllWorkoutsPage(initialParams: AllWorkoutsInitialParams.fromRouteExtra(state.extra)),
    ),
    GoRoute(
      path: WorkoutJournalRoute.path,
      name: WorkoutJournalRoute.name,
      pageBuilder: (_, state) => CustomTransitionPage<void>(
        key: state.pageKey,
        child: WorkoutJournalPage(initialParams: WorkoutJournalInitialParams.fromRouteExtra(state.extra)),
        transitionsBuilder: (_, animation, _, child) => SlideTransition(
          position: animation.drive(
            Tween(begin: const Offset(0, 1), end: Offset.zero).chain(CurveTween(curve: Curves.easeOutCubic)),
          ),
          child: child,
        ),
      ),
    ),
    for (final section in ProfileSection.values)
      GoRoute(
        path: ProfileSettingsRoute.path(section.slug),
        name: ProfileSettingsRoute.name(section.slug),
        builder: (_, state) =>
            ProfileSettingsPage(initialParams: ProfileSettingsInitialParams.fromRouteExtra(state.extra, section)),
      ),
    GoRoute(
      path: AllExercisesRoute.path,
      name: AllExercisesRoute.name,
      builder: (_, state) => AllExercisesPage(initialParams: AllExercisesInitialParams.fromRouteExtra(state.extra)),
    ),
    for (final measure in ProgressMeasure.values)
      GoRoute(
        path: ProgressMetricRoute.path(measure.slug),
        name: ProgressMetricRoute.name(measure.slug),
        builder: (_, state) =>
            MetricDetailPage(initialParams: MetricDetailInitialParams.fromRouteExtra(state.extra, measure)),
      ),
    GoRoute(
      path: ExerciseProgressRoute.path,
      name: ExerciseProgressRoute.name,
      builder: (context, state) => ExerciseProgressPage(
        initialParams: ExerciseProgressInitialParams.fromRouteExtra(state.extra),
      ),
    ),
    GoRoute(
      path: WorkoutJournalDetailsRoute.path,
      name: WorkoutJournalDetailsRoute.name,
      builder: (context, state) => WorkoutJournalDetailsPage(
        initialParams: WorkoutJournalDetailsInitialParams.fromRouteExtra(state.extra),
      ),
    ),
    GoRoute(
      path: ExerciseViewerRoute.path,
      name: ExerciseViewerRoute.name,
      builder: (context, state) =>
          ExerciseViewerPage(initialParams: ExerciseViewerInitialParams.fromRouteExtra(state.extra)),
    ),
    GoRoute(
      path: WorkoutOverviewRoute.path,
      name: WorkoutOverviewRoute.name,
      builder: (context, state) => WorkoutOverviewPage(
        initialParams: WorkoutOverviewInitialParams.fromRouteExtra(state.extra),
      ),
    ),
    GoRoute(
      path: WorkoutReorderRoute.path,
      name: WorkoutReorderRoute.name,
      builder: (context, state) => WorkoutReorderPage(
        initialParams: WorkoutReorderInitialParams.fromRouteExtra(state.extra),
      ),
    ),
    GoRoute(
      path: WorkoutReplaceExerciseRoute.path,
      name: WorkoutReplaceExerciseRoute.name,
      builder: (context, state) => WorkoutReplaceExercisePage(
        initialParams: WorkoutReplaceExerciseInitialParams.fromRouteExtra(state.extra),
      ),
    ),
    GoRoute(
      path: RestDurationRoute.path,
      name: RestDurationRoute.name,
      pageBuilder: (context, state) => UiKitModalBottomSheetPage<Duration>(
        key: state.pageKey,
        child: RestDurationPage(initialParams: RestDurationInitialParams.fromRouteExtra(state.extra)),
      ),
    ),
    GoRoute(
      path: WorkoutCompletionRoute.path,
      name: WorkoutCompletionRoute.name,
      builder: (context, state) =>
          WorkoutCompletionPage(initialParams: WorkoutCompletionInitialParams.fromRouteExtra(state.extra)),
    ),
    GoRoute(
      path: WorkoutRoute.path,
      name: WorkoutRoute.name,
      builder: (context, state) => WorkoutPage(
        initialParams: WorkoutInitialParams.fromRouteExtra(state.extra),
      ),
    ),
  ],
);
