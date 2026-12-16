import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/features/onboarding/agents/coach_connection_navigator.dart';
import 'package:fitai/features/onboarding/agents/coach_assistant.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AgentSetupNavigator extends CoachConnectionNavigator {
  const AgentSetupNavigator(super.app);
  void connected(CoachAssistant assistant) => app.pop(assistant);
  void openHome() => app.go(HomeRoute.path, extra: const HomeInitialParams());

  Future<bool> openAssistant(CoachAssistant assistant, String prompt) async {
    final host = switch (assistant) {
      CoachAssistant.chatGpt => 'chatgpt.com',
      CoachAssistant.claude => 'claude.ai',
      CoachAssistant.gemini => 'gemini.google.com',
      CoachAssistant.grok => 'grok.com',
      CoachAssistant.other => null,
    };
    if (host == null) {
      final result = await SharePlus.instance.share(ShareParams(text: prompt));
      return result.status != ShareResultStatus.unavailable;
    }
    return launchUrl(Uri.https(host, '/'), mode: LaunchMode.externalApplication);
  }

  void showError(String message) => app.showError(DisplayableError(message: message));
}
