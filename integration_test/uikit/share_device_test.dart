import 'package:fitai/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/saved_workout_scene.dart';
import 'design_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture share', (tester) async {
    await captureDesign(
      tester,
      binding,
      scene: savedWorkoutScene(),
      size: const Size(393, 852),
      scenario: 'share',
      images: [Assets.workout.sharePhoto.provider()],
    );
  });
}
