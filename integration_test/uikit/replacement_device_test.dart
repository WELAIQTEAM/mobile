import 'dart:convert';
import 'dart:ui' show FrameTiming;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/replacement_scene.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final frames = <String, Object?>{};
  testWidgets('Profile opening and scrolling replacement search', (tester) async {
    final policy = binding.framePolicy;
    binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
    addTearDown(() => binding.framePolicy = policy);
    final timings = <FrameTiming>[];
    void record(List<FrameTiming> batch) => timings.addAll(batch);
    binding.addTimingsCallback(record);
    addTearDown(() => binding.removeTimingsCallback(record));
    final photos = deviceOverviewPhotos()
      ..['hip_circles'] = MemoryImage(base64Decode(const String.fromEnvironment('hip_circles')));
    await tester.pumpWidget(MaterialApp(home: replacementScene(photos, 'scroll')));
    await tester.pumpAndSettle();
    await Future<void>.delayed(const Duration(milliseconds: 250));
    final budget = 1000000 / tester.view.display.refreshRate;
    void report(String name) {
      final ui = timings.map((t) => t.buildDuration.inMicroseconds).toList()..sort();
      final raster = timings.map((t) => t.rasterDuration.inMicroseconds).toList()..sort();
      if (ui.isEmpty) return;
      final missed = timings
          .where((t) => t.buildDuration.inMicroseconds > budget || t.rasterDuration.inMicroseconds > budget)
          .length;
      debugPrint(
        'Replacement $name: ${ui.length} frames, UI p50/p95 ${ui[ui.length ~/ 2]}/${ui[((ui.length - 1) * .95).round()]} us, raster ${raster[raster.length ~/ 2]}/${raster[((raster.length - 1) * .95).round()]} us, missed $missed, budget $budget us',
      );
      timings.clear();
    }

    report('open');
    final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    for (var i = 0; i < 2; i++) {
      await position.animateTo(1600, duration: const Duration(milliseconds: 800), curve: Curves.linear);
      await position.animateTo(0, duration: const Duration(milliseconds: 800), curve: Curves.linear);
      await Future<void>.delayed(const Duration(milliseconds: 250));
      report(i == 0 ? 'initial scroll' : 'warm scroll');
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
  for (final scenario in replacementScenarios) {
    testWidgets('Capture $scenario', (tester) async {
      final timings = <FrameTiming>[];
      void record(List<FrameTiming> batch) => timings.addAll(batch);
      binding.addTimingsCallback(record);
      addTearDown(() => binding.removeTimingsCallback(record));

      final photos = deviceOverviewPhotos()
        ..['hip_circles'] = MemoryImage(base64Decode(const String.fromEnvironment('hip_circles')));
      await captureDesign(
        tester,
        binding,
        scene: replacementScene(photos, scenario),
        size: const Size(393, 852),
        scenario: scenario,
        images: photos.values.toList(),
        prepare: (tester) async {
          if (scenario == 'search' || scenario == 'empty') {
            tester.testTextInput.register();
            addTearDown(tester.testTextInput.unregister);
            await tester.showKeyboard(find.byType(TextField));
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 250));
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
