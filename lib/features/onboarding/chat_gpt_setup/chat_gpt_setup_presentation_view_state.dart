import 'package:fitai/features/onboarding/chat_gpt_setup/chat_gpt_setup_initial_params.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_initial_params.dart';

abstract interface class ChatGptSetupViewState {
  String get connectionLink;
  CoachAssistant get assistant;
}

class ChatGptSetupPresentationViewState implements ChatGptSetupViewState {
  const ChatGptSetupPresentationViewState(this.assistant, this.connectionLink);
  factory ChatGptSetupPresentationViewState.initial(ChatGptSetupInitialParams params, String link) =>
      ChatGptSetupPresentationViewState(params.assistant, link);
  @override
  final String connectionLink;
  @override
  final CoachAssistant assistant;
}
