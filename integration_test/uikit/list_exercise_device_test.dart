import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/active_workout_scene.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture list_exercise on Android', (tester) async {
    final photos = deviceOverviewPhotos();
    await captureDesign(
      tester,
      binding,
      scene: await activeWorkoutScene(photos, historyThroughNovember13: true, mode: WorkoutSceneMode.listHistory),
      size: activeScrolledSize,
      scenario: 'list_exercise',
      images: const [],
      prepare: (tester) => openListHistory(tester, allSessions: false),
    );
  });
}
