import 'dart:convert';
import 'dart:io';
import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final device = Platform.environment['HOME_GOLDEN_DEVICE']!;
  Directory directory(String scene) =>
      Directory('build/uikit-goldens/figma/pages/ProfileSettingsPage/$scene/android/$device');
  await integrationDriver(
    onScreenshot: (name, png, [args]) async {
      final dir = directory(name.split('_').first);
      await dir.create(recursive: true);
      await File('${dir.path}/$name.png').writeAsBytes(png);
      return true;
    },
    responseDataCallback: (data) async {
      for (final entry in (data!['frames'] as Map).entries) {
        await File('${directory(entry.key).path}/capture.json').writeAsString(jsonEncode(entry.value));
      }
    },
  );
}
