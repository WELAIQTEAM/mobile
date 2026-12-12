import 'package:fitai/features/workouts/presentation/planned_set_format.dart';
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
    Future<List<List<int>>> measureScroll() async {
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
      return [
        for (final frame in frames) [frame.buildDuration.inMicroseconds, frame.rasterDuration.inMicroseconds],
      ];
    }

    data['scrollFrameUs'] = await measureScroll();
    // Repeat the actual six-set card without the overview header and overlays.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 16,
            itemBuilder: (_, _) => Padding(padding: const EdgeInsets.only(bottom: 8), child: squatHoldCard(photos)),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    data['cardScrollFrameUs'] = await measureScroll();
    data['refreshRateHz'] = tester.view.display.refreshRate;
    // Time just the formatter on an existing model, outside the frame samples.
    final exercise = overviewExercise([(40, 12), (50, 10), (55, 10), (60, 8), (65, 6), (70, 5)]);
    const batchSize = 1000;
    final batches = <int>[];
    final watch = Stopwatch();
    for (var batch = 0; batch <= 50; batch++) {
      var length = 0;
      watch.reset();
      watch.start();
      for (var i = 0; i < batchSize; i++) {
        length += overviewSetSummary(exercise).length;
      }
      watch.stop();
      expect(length, batchSize * overviewSetSummary(exercise).length);
      if (batch > 0) batches.add(watch.elapsedMicroseconds);
    }
    data['summaryBatchSize'] = batchSize;
    data['summaryBatchUs'] = batches;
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
