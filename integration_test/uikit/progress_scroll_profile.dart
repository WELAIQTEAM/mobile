import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Measure first layout separately from scrolling an already opened page.
Future<void> profileProgressScroll(
  WidgetTester tester,
  IntegrationTestWidgetsFlutterBinding binding,
  Widget scene,
) async {
  final policy = binding.framePolicy;
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
  addTearDown(() => binding.framePolicy = policy);
  final samples = <FrameTiming>[];
  final callback = samples.addAll;
  SchedulerBinding.instance.addTimingsCallback(callback);
  try {
    final watch = Stopwatch()..start();
    await tester.pumpWidget(MaterialApp(home: scene));
    await tester.pumpAndSettle();
    watch.stop();
    await Future<void>.delayed(const Duration(seconds: 1));
    final report = binding.reportData ??= {};
    List<List<int>> timings() => [
      for (final f in samples) [f.buildDuration.inMicroseconds, f.rasterDuration.inMicroseconds],
    ];
    report['firstSceneReadyUs'] = watch.elapsedMicroseconds;
    report['firstSceneFrameUs'] = timings();
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    Future<void> pass() async {
      for (final end in [scroll.maxScrollExtent, 0.0]) {
        await scroll.animateTo(end, duration: const Duration(milliseconds: 700), curve: Curves.linear);
      }
    }

    if (scroll.maxScrollExtent > 0) {
      await pass();
      await Future<void>.delayed(const Duration(seconds: 1));
      samples.clear();
      for (var i = 0; i < 3; i++) {
        await pass();
      }
      await Future<void>.delayed(const Duration(seconds: 1));
      report['scrollFrameUs'] = timings();
    }
  } finally {
    SchedulerBinding.instance.removeTimingsCallback(callback);
  }
}
