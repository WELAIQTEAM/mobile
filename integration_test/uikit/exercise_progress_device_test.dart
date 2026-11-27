import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/exercise_progress_scene.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture the exercise progress screen on the device compositor', (tester) async {
    final photos = deviceOverviewPhotos();
    await captureDesign(
      tester,
      binding,
      scene: exerciseProgressScene(photos['deadlift']!),
      size: exerciseProgressSize,
      scenario: 'exercise_progress',
      images: [photos['deadlift']!],
    );
  });
}
