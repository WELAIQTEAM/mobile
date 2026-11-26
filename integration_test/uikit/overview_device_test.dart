import 'package:fitai/gen/assets.gen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/overview_design_scene.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture the workout overview on the device compositor', (tester) async {
    final photos = deviceOverviewPhotos();
    await captureDesign(
      tester,
      binding,
      scene: overviewDesignScene(photos),
      size: overviewSize,
      scenario: 'overview',
      images: [Assets.workout.overviewFigma.provider(), ...photos.values],
    );
  });
}
