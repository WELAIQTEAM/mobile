import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:fitai/features/home/new_program/new_program_initial_params.dart';

enum TrainingGoal {
  run('5K run', '5K running'),
  mobility('Mobility', 'mobility'),
  muscle('Muscle gain', 'muscle gain'),
  home('Home workouts', 'home workouts'),
  other('Something else', 'a goal we can choose together');

  const TrainingGoal(this.label, this.request);
  final String label, request;
}

abstract interface class NewProgramViewState {
  CoachAssistant get assistant;
  TrainingGoal get goal;
  String get prompt;
  bool get copied;
}

class NewProgramPresentationViewState implements NewProgramViewState {
  const NewProgramPresentationViewState({
    required this.goal,
    this.assistant = CoachAssistant.chatGpt,
    this.copied = false,
  });
  factory NewProgramPresentationViewState.initial(NewProgramInitialParams params) =>
      NewProgramPresentationViewState(goal: TrainingGoal.run, assistant: params.assistant);
  @override
  final CoachAssistant assistant;
  @override
  final TrainingGoal goal;
  @override
  final bool copied;
  @override
  String get prompt =>
      '${assistant.label}, use welaiq-mcp to build me a new WELAIQ program: ${goal.request}, 3× a week. Create workout templates, set the weekly schedule and template order, then activate the program.';
  NewProgramPresentationViewState copyWith({TrainingGoal? goal, bool? copied}) =>
      NewProgramPresentationViewState(assistant: assistant, goal: goal ?? this.goal, copied: copied ?? this.copied);
}
