import 'dart:convert';
import 'dart:io';
import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() => integrationDriver(
  responseDataCallback: (data) async {
    if (data == null) return;
    final directory = Directory('build/checklist-profile')..createSync(recursive: true);
    for (final entry in data.entries) {
      if (entry.value is Map && (entry.value as Map).containsKey('warm')) {
        await File('${directory.path}/${entry.key}.json').writeAsString(jsonEncode(entry.value));
      }
    }
  },
);
