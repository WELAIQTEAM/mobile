import 'package:fitai/features/progress/exercise_progress/exercise_history_chart.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_history_sessions.dart';
import 'package:fitai/features/progress/progress/progress_panels.dart';
import 'dart:convert';
import 'dart:io';
import '../scenes/overview_design_scene.dart';
import '../scenes/exercise_progress_scene.dart';
import 'design_golden_binding.dart';

import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DesignGoldenBinding();
  testWidgets('Exercise progress at the design viewport', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('exercise_progress_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = exerciseProgressSize;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final (family, asset) in [
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      (FontFamily.onest, 'assets/fonts/Onest.ttf'),
      (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
    final photos = overviewPhotos(
      jsonDecode(File('test/uikit/scenes/overview_photos.json').readAsStringSync()) as Map<String, dynamic>,
    );
    final scene = exerciseProgressScene(photos['deadlift']!);
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(key: const ValueKey('exercise_progress'), child: scene),
      ),
    );
    await tester.runAsync(
      () => Future.wait(photos.values.map((image) => precacheImage(image, tester.element(find.byWidget(scene))))),
    );
    await tester.pumpAndSettle();
    final root = find.byKey(const ValueKey('exercise_progress'));
    await expectLater(root, matchesGoldenFile('goldens/pages/ExerciseProgressPage/exercise_progress.png'));
    await compareComponents(tester, root, [
      (find.byType(ExerciseHistoryChart), 'ExerciseHistoryChart/month'),
      (find.byType(ProgressMetricStrip), 'ProgressMetricStrip/exercise'),
      (find.byType(ExerciseHistorySession).first, 'ExerciseHistorySession/record'),
      (find.byType(ExerciseHistorySession).last, 'ExerciseHistorySession/first'),
    ]);
  });
}
