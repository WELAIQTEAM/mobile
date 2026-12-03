import 'package:fitai/features/onboarding/coach_selection/coach_selection_initial_params.dart';

class ChatGptSetupInitialParams {
  const ChatGptSetupInitialParams({this.assistant = CoachAssistant.chatGpt});
  final CoachAssistant assistant;

  static ChatGptSetupInitialParams fromRouteExtra(Object? extra) =>
      extra is ChatGptSetupInitialParams ? extra : const ChatGptSetupInitialParams();
}
