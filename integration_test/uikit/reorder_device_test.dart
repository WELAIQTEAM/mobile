import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/reorder_design_scene.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void main() => captureReorder();

void captureReorder({bool viewport = false}) {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture the workout reorder screen on the device compositor', (tester) async {
    final photos = deviceOverviewPhotos();
    await captureDesign(
      tester,
      binding,
      scene: reorderDesignScene(photos),
      size: viewport ? reorderViewportSize : reorderSize,
      scenario: viewport ? 'reorder_viewport' : 'reorder',
      images: photos.values.toList(),
    );
  });
}
