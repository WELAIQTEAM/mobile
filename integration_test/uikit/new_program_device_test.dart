import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/new_program_scene.dart';
import 'design_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'Capture the new program screen',
    (tester) => captureDesign(
      tester,
      binding,
      scene: const NewProgramScene(),
      size: const Size(393, 852),
      scenario: 'new_program',
      images: const [],
    ),
  );
}
