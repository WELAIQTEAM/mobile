import 'dart:convert';
import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final device = Platform.environment['HOME_GOLDEN_DEVICE'] ?? 'android_device';
  final scenario = Platform.environment['UIKIT_SCENARIO'] ?? 'pages/HomePage/home';
  final directory = Directory('build/uikit-goldens/figma/$scenario/android/$device');
  final multiFrame =
      scenario == 'pages/WorkoutReplaceExercisePage/replacement' ||
      scenario == 'pages/ExerciseViewerPage/technique' ||
      scenario == 'pages/WorkoutJournalPage/journal' ||
      scenario == 'components/UiKitBarChart/bar_chart';
  final owner = scenario.substring(0, scenario.lastIndexOf('/'));
  await directory.create(recursive: true);
  await integrationDriver(
    onScreenshot: (name, png, [args]) async {
      final target = multiFrame
          ? Directory(
              'build/uikit-goldens/figma/$owner/${name.substring(0, name.lastIndexOf('_'))}/android/$device',
            )
          : directory;
      await target.create(recursive: true);
      await File('${target.path}/$name.png').writeAsBytes(png);
      return true;
    },
    responseDataCallback: (data) async {
      if (data == null) return;
      final metadata = Map<String, dynamic>.of(data)..remove('screenshots');
      final frames = metadata.remove('frames');
      if (frames is Map && multiFrame) {
        for (final entry in frames.entries) {
          await File(
            'build/uikit-goldens/figma/$owner/${entry.key}/android/$device/capture.json',
          ).writeAsString(jsonEncode(entry.value));
        }
      } else {
        await File('${directory.path}/capture.json').writeAsString(jsonEncode(metadata));
      }
    },
  );
}
