import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/active_workout_scene.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture active_complete on Android', (tester) async {
    final photos = deviceOverviewPhotos();
    await captureDesign(
      tester,
      binding,
      scene: await activeWorkoutScene(photos, mode: WorkoutSceneMode.listComplete),
      size: const Size(393, 2590),
      scenario: 'active_complete',
      images: const [],
      prepare: (tester) async {
        expect(find.text('All sets done · 2 skipped'), findsOneWidget);
        expect(find.text('FINISH WORKOUT'), findsOneWidget);
      },
    );
  });
}
