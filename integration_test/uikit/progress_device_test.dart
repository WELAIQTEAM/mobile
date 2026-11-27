import '../../test/uikit/scenes/workout_completion_scene.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/progress_design_scene.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture the workout progress screen on the device compositor', (tester) async {
    final photos = deviceOverviewPhotos();
    await cacheMuscleSceneImages(const String.fromEnvironment('back'), const String.fromEnvironment('front'));
    await captureDesign(
      tester,
      binding,
      scene: progressDesignScene(photos),
      size: progressSize,
      scenario: 'progress',
      images: photos.values.toList(),
    );
  });
}
