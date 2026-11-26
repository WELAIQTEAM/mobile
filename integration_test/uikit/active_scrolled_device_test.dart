import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/active_workout_scene.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture active_scrolled on Android', (tester) async {
    final photos = deviceOverviewPhotos();
    await captureDesign(
      tester,
      binding,
      scene: await activeWorkoutScene(photos),
      size: activeScrolledSize,
      scenario: 'active_scrolled',
      images: const [],
      prepare: scrollWorkout,
    );
  });
}
