import 'dart:convert';
import 'dart:io';
import '../scenes/overview_design_scene.dart';
import 'design_golden_binding.dart';

import 'package:fitai/features/workouts/presentation/workout_exercise_actions.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_sheet_exercise_header.dart';
import '../scenes/exercise_actions_scene.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_action_sheet.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DesignGoldenBinding();
  testWidgets('Exercise action sheet on workout overview', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('exercise_actions_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = exerciseActionsSize;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final (family, asset) in [
      (FontFamily.onest, 'assets/fonts/Onest.ttf'),
      (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
    final photos = overviewPhotos(
      jsonDecode(File('test/uikit/scenes/overview_photos.json').readAsStringSync()) as Map<String, dynamic>,
    );
    WorkoutExerciseAction? selected;
    final scene = ExerciseActionsScene(photos, onSelected: (value) => selected = value);
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(key: const ValueKey('exercise_actions'), child: scene),
      ),
    );
    await tester.runAsync(
      () => Future.wait(
        [
          Assets.workout.overviewFigma.provider(),
          ...photos.values,
        ].map((image) => precacheImage(image, tester.element(find.byWidget(scene)))),
      ),
    );
    await tester.pumpAndSettle();
    final root = find.byKey(const ValueKey('exercise_actions'));
    await expectLater(root, matchesGoldenFile('goldens/pages/WorkoutOverviewPage/exercise_actions.png'));
    await compareComponents(tester, root, [
      (find.byType(UiKitSheetExerciseHeader), 'UiKitSheetExerciseHeader/superset'),
      (find.byType(UiKitSheetActions<WorkoutExerciseAction>), 'UiKitSheetActions/exercise_actions'),
    ]);
    await tester.tap(find.text('Replace exercise'));
    await tester.pumpAndSettle();
    expect(selected, WorkoutExerciseAction.replace);
    expect(find.byType(UiKitSheetExerciseHeader), findsNothing);
  });
}
