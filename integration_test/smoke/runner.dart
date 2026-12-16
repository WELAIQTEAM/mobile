import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import 'ai_agents_steps.dart';
import 'fixture.dart';
import 'production_replacement_steps.dart';
import 'replacement_steps.dart';
import 'workout_steps.dart';

void runSmoke(Future<void> Function() launch, {WorkoutFixture? fixture}) {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  testWidgets('Android smoke', (tester) async {
    final dir = await getTemporaryDirectory();
    final request = File('${dir.path}/fitai-smoke.json');
    if (!request.existsSync()) return;
    final input = jsonDecode(request.readAsStringSync()) as Map<String, dynamic>;
    request.deleteSync();
    final report = File('${dir.path}/fitai-smoke.jsonl');
    report.writeAsStringSync('');
    void record(String event, [Object? data]) {
      final line = jsonEncode({'run': input['run'], 'event': event, 'data': data});
      report.writeAsStringSync('$line\n', mode: FileMode.append, flush: true);
    }

    try {
      final workout = WorkoutSteps(tester, record);
      final steps = switch (input['flow']) {
        'ai_agents_connect' when fixture != null => AiAgentsSteps(workout, fixture..providers = []).connect,
        'ai_agents_programs' when fixture != null => AiAgentsSteps(
          workout,
          fixture..providers = ['chatgpt', 'chatgpt', 'claude'],
        ).programs,
        'workout_progress' => workout.definitions,
        'save_active' => workout.saveActive,
        'replacement_production' when fixture == null => ProductionReplacementSteps(workout).definitions,
        'replacement' || 'replacement_future' when fixture != null => ReplacementSteps(
          workout,
          fixture,
          future: input['flow'] == 'replacement_future',
        ).definitions,
        _ => throw StateError('Unknown scenario'),
      };
      final scenario = (input['steps'] as List).cast<String>();
      // Validate the whole sequence before any production side effects.
      expect(scenario, orderedEquals(steps.keys));
      await launch();
      for (final step in scenario) {
        record('step', step);
        await steps[step]!();
        expect(tester.takeException(), isNull);
        record('ok', step);
      }
      binding.allTestsPassed.future.then((ok) => record(ok ? 'passed' : 'failed', 'Flutter integration_test'));
    } catch (error) {
      record('failed', error is StateError ? error.message : error.runtimeType.toString());
      rethrow;
    }
  });
}
