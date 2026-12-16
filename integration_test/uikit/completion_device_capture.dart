import 'dart:ui' show FrameTiming;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/workout_completion_scene.dart';
import 'design_capture.dart';

void captureCompletion(String scenario) {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Capture completion $scenario', (tester) async {
    final scene = await completionScene(
      const String.fromEnvironment('back'),
      const String.fromEnvironment('front'),
      scenario,
    );
    if (scenario == 'summary_viewport') {
      final animated = await completionScene(
        const String.fromEnvironment('back'),
        const String.fromEnvironment('front'),
        scenario,
        animate: true,
      );
      final policy = binding.framePolicy;
      binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
      addTearDown(() => binding.framePolicy = policy);
      final timings = <FrameTiming>[];
      binding.addTimingsCallback(timings.addAll);
      await tester.pumpWidget(MaterialApp(home: animated));
      await tester.pump(const Duration(milliseconds: 520));
      expect(tester.widgetList<Opacity>(find.byType(Opacity)).any((o) => o.opacity > 0 && o.opacity < 1), isTrue);
      await tester.pump(const Duration(milliseconds: 4000));
      binding.removeTimingsCallback(timings.addAll);
      binding.framePolicy = policy;
      binding.reportData = {
        'motionFrames': [
          for (final t in timings) [t.buildDuration.inMicroseconds, t.rasterDuration.inMicroseconds],
        ],
      };
    }
    await captureDesign(
      tester,
      binding,
      scene: scene,
      size: completionSize(scenario),
      scenario: scenario,
      images: const [],
      prepare: scenario == 'leave' ? openCompletionLeave : null,
    );
  });
}
