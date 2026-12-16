import 'dart:convert';
import 'dart:io';
import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final device = Platform.environment['HOME_GOLDEN_DEVICE']!;
  final directories = <Directory>{};
  await integrationDriver(
    onScreenshot: (name, png, [args]) async {
      final scene = name.substring(0, name.lastIndexOf('_'));
      final owner = switch (scene) {
        'ai_agents' => 'AiAgentsPage',
        'agent_program' => 'AgentProgramPage',
        _ => 'AgentProgramsPage',
      };
      final dir = Directory('build/uikit-goldens/figma/pages/$owner/$scene/android/$device');
      await dir.create(recursive: true);
      directories.add(dir);
      await File('${dir.path}/$name.png').writeAsBytes(png);
      return true;
    },
    responseDataCallback: (data) async {
      final metadata = Map<String, dynamic>.of(data!)..remove('screenshots');
      await File('build/ai-agents/timings.json').writeAsString(jsonEncode(metadata.remove('timings')));
      for (final dir in directories) {
        await File('${dir.path}/capture.json').writeAsString(jsonEncode(metadata));
      }
    },
  );
}
