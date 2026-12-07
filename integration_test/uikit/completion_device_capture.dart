import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/workout_completion_scene.dart';
import 'design_capture.dart';

void captureCompletion(String scenario) {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture completion $scenario', (tester) async {
    final scene = await completionScene(
      const String.fromEnvironment('back'),
      const String.fromEnvironment('front'),
      scenario,
    );
    await captureDesign(
      tester,
      binding,
      scene: scene,
      size: completionSize(scenario),
      scenario: scenario,
      images: const [],
      prepare: scenario == 'leave' ? openCompletionLeave : null,
    );
  });
}
