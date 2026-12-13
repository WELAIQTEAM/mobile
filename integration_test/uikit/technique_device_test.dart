import 'dart:convert';
import 'dart:ui' show FrameTiming;
import 'package:fitai/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/active_workout_scene.dart';
import '../../test/uikit/scenes/technique_scene.dart';
import '../../test/uikit/scenes/video_capture_scene.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final frames = <String, Object?>{};
  for (final scenario in [
    'exercise_viewer',
    'technique',
    'technique_tips',
    'active_technique',
    'active_tips',
    'active_log',
  ]) {
    testWidgets('Capture $scenario', (tester) async {
      final timings = <FrameTiming>[];
      void record(List<FrameTiming> batch) => timings.addAll(batch);
      binding.addTimingsCallback(record);
      addTearDown(() => binding.removeTimingsCallback(record));
      final still = MemoryImage(base64Decode(const String.fromEnvironment('videoFrame')));
      installStillVideo(still);
      final active = scenario.startsWith('active');
      final photos = deviceOverviewPhotos();
      await captureDesign(
        tester,
        binding,
        scene: active ? await activeWorkoutScene(photos, mode: WorkoutSceneMode.video) : await techniqueScene(photos),
        size: const Size(393, 852),
        scenario: scenario,
        images: [still, Assets.workout.technique.provider()],
        prepare: (tester) async {
          if (scenario == 'exercise_viewer') return;
          await tapTechniqueControl(tester, 'Technique');
          if (scenario.endsWith('tips') || scenario == 'active_log') {
            timings.clear();
            await tapTechniqueControl(tester, 'Technique tips');
            expect(find.text('KEY CUES'), findsOneWidget);
          }
          if (scenario == 'active_log') {
            await tester.tap(find.byTooltip('Collapse to video'));
            await tester.pumpAndSettle();
            await tapTechniqueControl(tester, 'Overview');
            await tapTechniqueControl(tester, 'Tap to open log');
            expect(find.text('SUPERSET 1 · A1 · ROUND 2 OF 3'), findsOneWidget);
          }
        },
      );
      final data = binding.reportData!;
      final ui = timings.map((t) => t.buildDuration.inMicroseconds).toList()..sort();
      final raster = timings.map((t) => t.rasterDuration.inMicroseconds).toList()..sort();
      final budget = 1000000 / tester.view.display.refreshRate;
      frames[scenario] = {
        'uiMicros': ui,
        'rasterMicros': raster,
        'budgetMicros': budget,
        'overBudget': timings
            .where((t) => t.buildDuration.inMicroseconds > budget || t.rasterDuration.inMicroseconds > budget)
            .length,
        for (final key in ['offsets', 'dpr', 'physicalWidth', 'sceneHeight', 'textScale', 'os', 'buildMode'])
          key: data[key],
      };
      data['frames'] = frames;
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  }
}
