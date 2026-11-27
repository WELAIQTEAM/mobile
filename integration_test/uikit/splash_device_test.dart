import 'package:fitai/features/splash/splash_layout.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'design_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture the assembled splash logo on Android', (tester) async {
    await captureDesign(
      tester,
      binding,
      scene: const SplashLayout(),
      size: const Size(393, 852),
      scenario: 'splash',
      images: [],
    );
  });
}
