import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/workout_journal_scene.dart';
import 'design_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final frames = <String, Object?>{};
  for (final entry in calendarScenarios.entries) {
    testWidgets('Workout calendar ${entry.key}', (tester) async {
      await captureDesign(
        tester,
        binding,
        scene: workoutJournalScene(selectedDay: entry.value),
        size: journalSize,
        scenario: entry.key,
        images: const [],
      );
      final data = binding.reportData!;
      frames[entry.key] = {
        for (final field in ['offsets', 'dpr', 'physicalWidth', 'sceneHeight', 'textScale', 'os', 'buildMode'])
          field: data[field],
      };
      data['frames'] = frames;
    });
  }
}
