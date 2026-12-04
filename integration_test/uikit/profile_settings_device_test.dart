import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import '../../test/uikit/scenes/profile_settings_scene.dart';
import 'design_capture.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const deletionOnly = bool.fromEnvironment('accountDeletionOnly');
  if (deletionOnly) {
    testWidgets('First and repeated opens of the deletion sheet', (tester) async {
      final photo = MemoryImage(base64Decode(const String.fromEnvironment('portrait')));
      final original = binding.framePolicy;
      binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
      addTearDown(() => binding.framePolicy = original);
      await tester.pumpWidget(MaterialApp(home: profileSettingsScene('privacy', photo)));
      await tester.pumpAndSettle();
      final frames = <FrameTiming>[];
      final callback = frames.addAll;
      SchedulerBinding.instance.addTimingsCallback(callback);
      addTearDown(() => SchedulerBinding.instance.removeTimingsCallback(callback));
      final report = binding.reportData ??= {};
      report['refreshRate'] = tester.view.display.refreshRate;
      for (var i = 0; i < 4; i++) {
        await Future<void>.delayed(const Duration(seconds: 1));
        frames.clear();
        await tester.tap(find.text('Delete account'));
        await tester.pumpAndSettle();
        expect(find.text('DELETE ACCOUNT?'), findsOneWidget);
        await Future<void>.delayed(const Duration(seconds: 1));
        final key = i == 0 ? 'firstOpenFrameUs' : 'warmOpenFrameUs';
        (report[key] ??= <List<int>>[]).addAll([
          for (final frame in frames) [frame.buildDuration.inMicroseconds, frame.rasterDuration.inMicroseconds],
        ]);
        await tester.tapAt(const Offset(12, 20));
        await tester.pumpAndSettle();
        expect(find.text('DELETE ACCOUNT?'), findsNothing);
      }
    });
  }
  for (final scene in deletionOnly ? ['privacy', 'delete'] : profileSettingsScenes) {
    testWidgets('Capture profile $scene', (tester) async {
      final photo = MemoryImage(base64Decode(const String.fromEnvironment('portrait')));
      await captureDesign(
        tester,
        binding,
        scene: profileSettingsScene(scene, photo),
        size: profileSettingsSize,
        scenario: scene,
        images: [photo],
        prepare: (tester) => prepareProfileSheet(tester, scene),
      );
      final report = binding.reportData!;
      (report['frames'] ??= <String, dynamic>{})[scene] = {
        for (final entry in report.entries)
          if (entry.key != 'frames' && entry.key != 'screenshots') entry.key: entry.value,
      };
    });
  }
}
