import 'package:fitai/features/onboarding/agents/coach_assistant.dart';

class NewProgramInitialParams {
  const NewProgramInitialParams({this.assistant = CoachAssistant.chatGpt});
  final CoachAssistant assistant;
  static NewProgramInitialParams fromRouteExtra(Object? extra) =>
      extra is NewProgramInitialParams ? extra : const NewProgramInitialParams();
}
