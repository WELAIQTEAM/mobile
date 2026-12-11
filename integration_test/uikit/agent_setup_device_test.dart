import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/coach_onboarding_scene.dart';
import 'design_capture.dart';
import 'progress_scroll_profile.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  setUp(configureCoachScene);
  testWidgets('Profile first layout and warm scrolling on a short viewport', (tester) async {
    await profileProgressScroll(
      tester,
      binding,
      Align(
        alignment: Alignment.topCenter,
        child: SizedBox(height: 600, child: agentSetupScene()),
      ),
    );
  });
  testWidgets('Capture AgentSetup on Android', (tester) async {
    await captureDesign(
      tester,
      binding,
      scene: agentSetupScene(),
      size: coachSize,
      scenario: 'agent_setup',
      images: const [],
    );
  });
}
