abstract final class SplashRoute {
  static const path = '/';
  static const name = 'splash';
}

abstract final class NewProgramRoute {
  static const path = '/programs/new';
  static const name = 'newProgram';
}

abstract final class HomeRoute {
  static const path = '/home';
  static const name = 'home';
}

abstract final class ProfileRoute {
  static const path = '/profile';
  static const name = 'profile';
}

abstract final class ProfileSettingsRoute {
  static String path(String section) => '/profile/$section';
  static String name(String section) => 'profile-$section';
}

abstract final class ProgressRoute {
  static const path = '/progress';
  static const name = 'progress';
}

abstract final class AllExercisesRoute {
  static const path = '/progress/exercises';
  static const name = 'all-exercises';
}

abstract final class ProgressMetricRoute {
  static String path(String slug) => '/progress/$slug';
  static String name(String slug) => 'progress-$slug';
}

abstract final class ExerciseProgressRoute {
  static const path = '/progress/exercise';
  static const name = 'exercise-progress';
}

abstract final class FirstOpenRoute {
  static const path = '/first-open';
  static const name = 'first-open';
}

abstract final class AuthEntryRoute {
  static const path = '/auth';
  static const name = 'auth-entry';
}

abstract final class ExerciseViewerRoute {
  static const path = '/workout/exercise';
  static const name = 'exercise-viewer';
}

abstract final class WorkoutOverviewRoute {
  static const path = '/workout';
  static const name = 'workout-overview';
}

abstract final class WorkoutReorderRoute {
  static const path = '/workout/reorder';
  static const name = 'workout-reorder';
}

abstract final class WorkoutReplaceExerciseRoute {
  static const path = '/workout/replace-exercise';
  static const name = 'workout-replace-exercise';
}

abstract final class RestDurationRoute {
  static const path = '/workout/rest-duration';
  static const name = 'rest-duration';
}

abstract final class WorkoutCompletionRoute {
  static const path = '/workout/completion';
  static const name = 'workout-completion';
}

abstract final class WorkoutRoute {
  static const path = '/workout/session';
  static const name = 'workout-session';
}

abstract final class AllWorkoutsRoute {
  static const path = '/progress/all-workouts';
  static const name = 'all-workouts';
}

abstract final class WorkoutJournalRoute {
  static const path = '/journal';
  static const name = 'workout-journal';
}

abstract final class WorkoutJournalDetailsRoute {
  static const path = '/journal/details';
  static const name = 'workout-journal-details';
}

abstract final class CoachSelectionRoute {
  static const path = '/onboarding/coach';
  static const name = 'coach_selection';
}

abstract final class AgentSetupRoute {
  static const path = '/onboarding/agent-setup';
  static const name = 'agent_setup';
}

abstract final class AiAgentsRoute {
  static const path = '/ai-agents';
  static const name = 'aiAgents';
}

abstract final class AgentProgramsRoute {
  static const path = '/agent-programs';
  static const name = 'agentPrograms';
}

abstract final class AgentProgramRoute {
  static const path = '/agent-program';
  static const name = 'agentProgram';
}
