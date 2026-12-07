import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/profile_scene.dart';
import 'design_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const multiple = bool.fromEnvironment('multiplePrograms');
  testWidgets('Capture profile on Android', (tester) async {
    final portrait = MemoryImage(base64Decode(const String.fromEnvironment('portrait')));
    await captureDesign(
      tester,
      binding,
      scene: profileScene(portrait, multiple: multiple),
      size: multiple ? profileMultipleSize : profileSize,
      scenario: multiple ? 'profile_multiple' : 'profile',
      images: [portrait],
    );
  });
}
