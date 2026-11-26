import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/workout_journal_scene.dart';
import 'design_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Workout history on Android', (tester) async {
    final scene = await workoutJournalScene(
      const String.fromEnvironment('back'),
      const String.fromEnvironment('front'),
    );
    await captureDesign(tester, binding, scene: scene, size: journalSize, scenario: 'journal', images: const []);
  });
}
