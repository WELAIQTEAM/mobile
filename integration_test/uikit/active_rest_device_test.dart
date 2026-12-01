import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/active_workout_scene.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture active_rest on Android', (tester) async {
    final photos = deviceOverviewPhotos();
    await captureDesign(
      tester,
      binding,
      scene: await activeWorkoutScene(photos, mode: WorkoutSceneMode.listRest),
      size: activeScrolledSize,
      scenario: 'active_rest',
      images: const [],
      prepare: scrollToRoundRest,
    );
  });
}
