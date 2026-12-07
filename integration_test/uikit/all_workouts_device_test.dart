import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/all_workouts_scene.dart';
import 'design_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'All workouts monthly history on Android',
    (tester) => captureDesign(
      tester,
      binding,
      size: allWorkoutsSize,
      scene: allWorkoutsScene(),
      scenario: 'all_workouts',
      images: const [],
    ),
  );
}
