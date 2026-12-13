import 'progress_scroll_profile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/all_exercises_scene.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  if (!const bool.fromEnvironment('visualOnly')) {
    testWidgets(
      'Profile first layout and warm scrolling',
      (tester) => profileProgressScroll(tester, binding, allExercisesScene(deviceOverviewPhotos())),
    );
  }
  testWidgets('Capture the all exercises screen on the device compositor', (tester) async {
    final photos = deviceOverviewPhotos();
    await captureDesign(
      tester,
      binding,
      scene: allExercisesScene(photos),
      size: allExercisesSize,
      scenario: 'all_exercises',
      images: photos.values.toList(),
    );
  });
}
