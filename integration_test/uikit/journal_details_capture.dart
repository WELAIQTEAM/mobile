import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/journal_details_scene.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void captureJournalDetails(String scenario) {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture journal $scenario', (tester) async {
    final scene = await journalDetailsScene(deviceOverviewPhotos(), scenario);
    await captureDesign(
      tester,
      binding,
      scene: scene,
      size: journalDetailsSize(scenario),
      scenario: scenario,
      images: const [],
      prepare: scenario == 'edited' ? editJournalScene : null,
    );
  });
}
