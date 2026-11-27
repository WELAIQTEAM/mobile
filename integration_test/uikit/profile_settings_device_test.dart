import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/profile_settings_scene.dart';
import 'design_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  for (final scene in profileSettingsScenes) {
    testWidgets('Capture profile $scene', (tester) async {
      final photo = MemoryImage(base64Decode(const String.fromEnvironment('portrait')));
      await captureDesign(
        tester,
        binding,
        scene: profileSettingsScene(scene, photo),
        size: profileSettingsSize,
        scenario: scene,
        images: [photo],
        prepare: (tester) => prepareProfileSheet(tester, scene),
      );
      final report = binding.reportData!;
      (report['frames'] ??= <String, dynamic>{})[scene] = {
        for (final entry in report.entries)
          if (entry.key != 'frames' && entry.key != 'screenshots') entry.key: entry.value,
      };
    });
  }
}
