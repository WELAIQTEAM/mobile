import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final device = Platform.environment['HOME_GOLDEN_DEVICE'] ?? 'android_device';
  final scenario = Platform.environment['UIKIT_SCENARIO'] ?? 'pages/HomePage/home';
  final directory = Directory('build/uikit-goldens/figma/$scenario/android/$device');
  await directory.create(recursive: true);
  await integrationDriver(
    onScreenshot: (name, png, [args]) async {
      await File('${directory.path}/$name.png').writeAsBytes(png);
      return true;
    },
    responseDataCallback: (data) async {
      if (data == null) return;
      final metadata = Map<String, dynamic>.of(data)..remove('screenshots');
      await File('${directory.path}/capture.json').writeAsString(jsonEncode(metadata));
    },
  );
}
