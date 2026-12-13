import 'dart:convert';
import 'dart:io';
import 'package:fitai/features/workouts/workout/video/workout_video_controls.dart';
import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import '../scenes/active_workout_scene.dart';
import '../scenes/overview_design_scene.dart';
import '../scenes/technique_scene.dart';
import '../scenes/video_capture_scene.dart';
import 'design_golden_binding.dart';

void main() {
  DesignGoldenBinding();
  for (final active in [false, true]) {
    testWidgets('Technique in ${active ? 'active workout' : 'viewer'}', (tester) async {
      final original = goldenFileComparator;
      goldenFileComparator = DesignGoldenComparator('technique_golden_test.dart');
      addTearDown(() => goldenFileComparator = original);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 852);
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
      final still = MemoryImage(File('test/uikit/scenes/workout_video_round.webp').readAsBytesSync());
      installStillVideo(still);
      final scene = await tester.runAsync(
        () => active ? activeWorkoutScene(photos, mode: WorkoutSceneMode.video) : techniqueScene(photos),
      );
      const key = ValueKey('technique');
      final root = find.byKey(key);
      final app = MaterialApp(
        home: RepaintBoundary(key: key, child: scene!),
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        for (final image in <ImageProvider>[still, Assets.workout.technique.provider()]) {
          await precacheImage(image, tester.element(root));
        }
      });
      await tester.pumpAndSettle();
      bool selected() => tester.widget<WorkoutVideoModeSelector>(find.byType(WorkoutVideoModeSelector)).technique;
      Future<void> snapshot(String name) => expectLater(
        root,
        matchesGoldenFile('goldens/pages/${active ? 'WorkoutPage' : 'ExerciseViewerPage'}/$name.png'),
      );
      expect(selected(), isFalse);
      if (!active) {
        await snapshot('exercise_viewer');
        await tester.flingFrom(const Offset(300, 400), const Offset(-240, 0), 800);
        await tester.pumpAndSettle();
        expect(selected(), isTrue);
        await tester.flingFrom(const Offset(80, 400), const Offset(240, 0), 800);
        await tester.pumpAndSettle();
        expect(selected(), isFalse);
      }
      await tapTechniqueControl(tester, 'Technique');
      expect(selected(), isTrue);
      await snapshot('technique');
      await tapTechniqueControl(tester, 'Technique tips');
      expect(find.text('KEY CUES'), findsOneWidget);
      expect(find.text('ROMANIAN DEADLIFT'), findsOneWidget);
      await snapshot('technique_tips');
      await tester.tap(find.byTooltip('Collapse to video'));
      await tester.pumpAndSettle();
      expect(selected(), isTrue);
      await tapTechniqueControl(tester, 'Overview');
      expect(selected(), isFalse);
      expect(find.text('ROMANIAN DEADLIFT'), findsOneWidget);
      if (active) {
        expect(find.text('Round 2 · 72 kg × 10'), findsOneWidget);
        await tapTechniqueControl(tester, 'Tap to open log');
        expect(find.text('SUPERSET 1 · A1 · ROUND 2 OF 3'), findsOneWidget);
      } else {
        await tapTechniqueControl(tester, 'Technique');
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpWidget(app);
        await tester.pumpAndSettle();
        expect(selected(), isFalse);
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    });
  }
}
