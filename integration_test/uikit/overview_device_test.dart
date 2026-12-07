import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/overview_design_scene.dart';
import 'design_capture.dart';
import 'overview_photos.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Profile warm overview scrolling', (tester) async {
    final previousPolicy = binding.framePolicy;
    binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
    addTearDown(() => binding.framePolicy = previousPolicy);
    final photos = deviceOverviewPhotos();
    final openFrames = <FrameTiming>[];
    final openCallback = openFrames.addAll;
    SchedulerBinding.instance.addTimingsCallback(openCallback);
    final openTime = Stopwatch()..start();
    await tester.pumpWidget(MaterialApp(home: overviewDesignScene(photos)));
    final context = tester.element(find.byType(CustomScrollView));
    await Future.wait(
      [Assets.workout.overviewFigma.provider(), ...photos.values].map((image) => precacheImage(image, context)),
    );
    await tester.pumpAndSettle();
    openTime.stop();
    await Future<void>.delayed(const Duration(seconds: 1));
    SchedulerBinding.instance.removeTimingsCallback(openCallback);
    final data = binding.reportData ??= {};
    data['firstSceneReadyUs'] = openTime.elapsedMicroseconds;
    data['firstSceneFrameUs'] = [
      for (final frame in openFrames) [frame.buildDuration.inMicroseconds, frame.rasterDuration.inMicroseconds],
    ];
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    Future<void> pass() async {
      for (final end in [scroll.maxScrollExtent, 0.0]) {
        await scroll.animateTo(end, duration: const Duration(milliseconds: 900), curve: Curves.linear);
      }
    }

    await pass();
    await Future<void>.delayed(const Duration(seconds: 1));
    final frames = <FrameTiming>[];
    final callback = frames.addAll;
    SchedulerBinding.instance.addTimingsCallback(callback);
    try {
      for (var repeat = 0; repeat < 3; repeat++) {
        await pass();
      }
      await Future<void>.delayed(const Duration(seconds: 1));
    } finally {
      SchedulerBinding.instance.removeTimingsCallback(callback);
    }
    expect(frames, isNotEmpty);
    data['scrollFrameUs'] = [
      for (final frame in frames) [frame.buildDuration.inMicroseconds, frame.rasterDuration.inMicroseconds],
    ];
  }, skip: const bool.fromEnvironment('visualOnly'));
  testWidgets('Capture the workout overview on the device compositor', (tester) async {
    final photos = deviceOverviewPhotos();
    await captureDesign(
      tester,
      binding,
      scene: overviewDesignScene(photos),
      size: overviewSize,
      scenario: 'overview',
      images: [Assets.workout.overviewFigma.provider(), ...photos.values],
    );
  });
}
