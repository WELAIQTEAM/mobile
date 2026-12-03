import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/onboarding/agents/coach_connection_navigator.dart';
import 'package:fitai/features/onboarding/coach_selection/coach_selection_initial_params.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class ChatGptSetupNavigator extends CoachConnectionNavigator {
  const ChatGptSetupNavigator(super.app);
  Future<bool> openAssistant(CoachAssistant assistant, String link) async {
    final host = switch (assistant) {
      CoachAssistant.chatGpt => 'chatgpt.com',
      CoachAssistant.claude => 'claude.ai',
      CoachAssistant.gemini => 'gemini.google.com',
      CoachAssistant.other => null,
    };
    if (host == null) {
      final result = await SharePlus.instance.share(ShareParams(text: link));
      return result.status != ShareResultStatus.unavailable;
    }
    return launchUrl(Uri.https(host, '/'), mode: LaunchMode.externalApplication);
  }

  void showError(String message) => app.showError(DisplayableError(message: message));
}
