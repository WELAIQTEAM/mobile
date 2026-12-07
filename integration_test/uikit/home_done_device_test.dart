import 'package:fitai/gen/assets.gen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/home_design_scene.dart';
import 'design_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture home_done', (tester) async {
    await captureDesign(
      tester,
      binding,
      scene: const HomeDesignScene(completed: true),
      size: homeDoneDesignSize,
      scenario: 'home_done',
      images: [Assets.home.coach.provider()],
    );
  });
}
