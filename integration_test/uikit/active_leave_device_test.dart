import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/active_workout_scene.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture active_leave on Android', (tester) async {
    final photos = deviceOverviewPhotos();
    await captureDesign(
      tester,
      binding,
      scene: await activeWorkoutScene(photos, mode: WorkoutSceneMode.listLeave),
      size: activeScrolledSize,
      scenario: 'active_leave',
      images: const [],
      prepare: (tester) async {
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();
        expect(find.text('LEAVE WORKOUT?'), findsOneWidget);
        await tester.tap(find.text('KEEP TRAINING'));
        await tester.pumpAndSettle();
        // Dispatch the same route-level back request Flutter receives from Android.
        await Navigator.of(tester.element(find.byTooltip('Back'))).maybePop();
        await tester.pumpAndSettle();
        expect(find.text('LEAVE WORKOUT?'), findsOneWidget);
        await tester.tap(find.text('DISCARD WORKOUT'));
        await tester.pumpAndSettle();
        expect(find.text('LEAVE WORKOUT?'), findsOneWidget);
      },
    );
    await tester.tap(find.text('KEEP TRAINING'));
    await tester.pumpAndSettle();
    expect(find.text('LEAVE WORKOUT?'), findsNothing);
  });
}
