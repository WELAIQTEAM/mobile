import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/set_states_scene.dart';
import 'design_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture all five set logging states on Android', (tester) async {
    await captureDesign(
      tester,
      binding,
      scene: const SetStatesScene(),
      size: setStatesSize,
      scenario: 'set_states',
      images: const [],
      prepare: focusActiveSet,
    );
  });
}
