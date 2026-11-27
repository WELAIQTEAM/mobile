import '../scenes/workout_completion_scene.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_components.dart';
import 'package:fitai/features/progress/progress/progress_panels.dart';
import 'package:fitai/features/progress/progress/progress_volume_card.dart';
import 'dart:convert';
import 'dart:io';
import '../scenes/overview_design_scene.dart';
import '../scenes/progress_design_scene.dart';
import 'design_golden_binding.dart';

import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DesignGoldenBinding();
  testWidgets('Progress at the design viewport', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('progress_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = progressSize;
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
    final muscles = jsonDecode(File('test/uikit/scenes/completion_muscles.json').readAsStringSync());
    await tester.runAsync(() => cacheMuscleSceneImages(muscles['back'], muscles['front']));
    final scene = progressDesignScene(photos);
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(key: const ValueKey('progress'), child: scene),
      ),
    );
    await tester.runAsync(
      () => Future.wait(photos.values.map((image) => precacheImage(image, tester.element(find.byWidget(scene))))),
    );
    await tester.pumpAndSettle();
    final root = find.byKey(const ValueKey('progress'));
    await expectLater(root, matchesGoldenFile('goldens/pages/ProgressPage/progress.png'));
    await compareComponents(tester, root, [
      (find.byType(ProgressPeriodTabs), 'ProgressPeriodTabs/month'),
      (find.byType(ProgressVolumeCard), 'ProgressVolumeCard/month'),
      (find.byType(ProgressMetrics), 'ProgressMetrics/month'),
      (find.byType(ProgressRecordCard), 'ProgressRecordCard/month'),
      (find.byType(ProgressExerciseList), 'ProgressExerciseList/month'),
      (find.byType(CompletionMuscles), 'CompletionMuscles/progress'),
    ]);
  });
}
