import 'package:fitai/gen/assets.gen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/welcome_scene.dart';
import 'design_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture welcome on Android', (tester) async {
    await captureDesign(
      tester,
      binding,
      scene: welcomeScene(),
      size: welcomeSize,
      scenario: 'welcome',
      images: [Assets.uikit.welcomeCoach.provider()],
    );
  });
}
