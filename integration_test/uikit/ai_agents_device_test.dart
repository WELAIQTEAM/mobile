import 'dart:ui' show FrameTiming;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/features/ai_agents/agent_flow.dart';
import '../../test/uikit/scenes/ai_agents_scene.dart';
import 'design_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Navigate the production router against isolated API fixtures', (tester) async {
    final metrics = <String, Object>{};
    await agentFlow(
      tester,
      measure: (name, action) async {
        await tester.pumpAndSettle();
        await Future<void>.delayed(const Duration(milliseconds: 200));
        final frames = <FrameTiming>[];
        void collect(List<FrameTiming> batch) => frames.addAll(batch);
        binding.addTimingsCallback(collect);
        try {
          await action();
          await Future<void>.delayed(const Duration(milliseconds: 250));
        } finally {
          binding.removeTimingsCallback(collect);
        }
        expect(frames, isNotEmpty);
        final budget = 1000000 / tester.view.display.refreshRate;
        Map<String, Object> stats(Iterable<Duration> values) {
          final sorted = values.map((d) => d.inMicroseconds).toList()..sort();
          return {'p50Us': sorted[(sorted.length * .5).ceil() - 1], 'p95Us': sorted[(sorted.length * .95).ceil() - 1]};
        }

        metrics[name] = {
          'frames': frames.length,
          'budgetUs': budget,
          'ui': stats(frames.map((f) => f.buildDuration)),
          'raster': stats(frames.map((f) => f.rasterDuration)),
          'overBudgetPct':
              100 *
              frames
                  .where((f) => f.buildDuration.inMicroseconds > budget || f.rasterDuration.inMicroseconds > budget)
                  .length /
              frames.length,
        };
      },
    );
    binding.reportData = {'timings': metrics};
  });
  for (final scenario in agentScenes.keys) {
    testWidgets(
      'Capture $scenario',
      (tester) => captureDesign(
        tester,
        binding,
        scene: AgentScene(scenario),
        size: const Size(393, 852),
        scenario: scenario,
        images: const [],
      ),
    );
  }
}
