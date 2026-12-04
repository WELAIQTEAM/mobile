import '../scenes/all_exercises_scene.dart';
import '../scenes/bar_chart_scene.dart';
import 'package:fitai/features/progress/progress/progress_week_widgets.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/progress/progress/progress_panels.dart';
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
    await _loadFonts();
    final photos = overviewPhotos(
      jsonDecode(File('test/uikit/scenes/overview_photos.json').readAsStringSync()) as Map<String, dynamic>,
    );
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
      (find.byType(ProgressExerciseList), 'ProgressExerciseList/month'),
    ]);
  });
  testWidgets('All exercises at the design viewport', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('progress_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = allExercisesSize;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _loadFonts();
    final photos = overviewPhotos(
      jsonDecode(File('test/uikit/scenes/overview_photos.json').readAsStringSync()) as Map<String, dynamic>,
    );
    final scene = allExercisesScene(photos);
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(key: const ValueKey('all_exercises'), child: scene),
      ),
    );
    await tester.runAsync(
      () => Future.wait(photos.values.map((p) => precacheImage(p, tester.element(find.byWidget(scene))))),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(const ValueKey('all_exercises')),
      matchesGoldenFile('goldens/pages/AllExercisesPage/all_exercises.png'),
    );
  });
  for (final measure in ProgressMeasure.values) {
    testWidgets('Progress detail ${measure.slug}', (tester) async {
      final original = goldenFileComparator;
      goldenFileComparator = DesignGoldenComparator('progress_golden_test.dart');
      addTearDown(() => goldenFileComparator = original);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = detailSceneSize(measure);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await _loadFonts();
      final key = ValueKey(measure);
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(key: key, child: detailDesignScene(measure)),
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(find.byKey(key), matchesGoldenFile('goldens/pages/MetricDetailPage/${measure.slug}.png'));
    });
  }
  testWidgets('Bar chart weekly selection and scrollable history', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('progress_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = detailSceneSize(ProgressMeasure.volume);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await _loadFonts();
    const key = ValueKey('volume-chart');
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(key: key, child: barChartWeekScene()),
      ),
    );
    await tester.pumpAndSettle();
    final chart = find.byType(WeekMetricCard);
    await compareComponents(tester, find.byKey(key), [(chart, 'UiKitBarChart/week')]);
    await tester.tap(find.descendant(of: chart, matching: find.text('9\nMon')));
    await tester.pumpAndSettle();
    await compareComponents(tester, find.byKey(key), [(chart, 'UiKitBarChart/week_selected')]);
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(key: key, child: barChartHistoryScene()),
      ),
    );
    await tester.pumpAndSettle();
    await compareComponents(tester, find.byKey(key), [(find.byType(WeekCard), 'UiKitBarChart/history')]);
  });
}

Future<void> _loadFonts() async {
  for (final (family, asset) in [
    ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
    (FontFamily.onest, 'assets/fonts/Onest.ttf'),
    (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
  ]) {
    await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
  }
}
