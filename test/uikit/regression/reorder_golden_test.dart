import 'dart:convert';
import 'dart:io';
import '../scenes/overview_design_scene.dart';
import '../scenes/reorder_design_scene.dart';
import 'design_golden_binding.dart';

import 'package:fitai/uikit/components/exercise/ui_kit_exercise_card.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_overview_superset.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DesignGoldenBinding();
  testWidgets('Workout reorder at the design viewport', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('reorder_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = reorderSize;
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
    final scene = reorderDesignScene(photos);
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(key: const ValueKey('reorder'), child: scene),
      ),
    );
    await tester.runAsync(
      () => Future.wait(photos.values.map((image) => precacheImage(image, tester.element(find.byWidget(scene))))),
    );
    await tester.pumpAndSettle();
    final root = find.byKey(const ValueKey('reorder'));
    await expectLater(root, matchesGoldenFile('goldens/pages/WorkoutReorderPage/reorder.png'));
    await compareComponents(tester, root, [
      (find.byType(UiKitExerciseCard).first, 'UiKitExerciseCard/reorder'),
      (find.byType(UiKitOverviewSuperset).first, 'UiKitOverviewSuperset/reorder'),
      (find.byType(UiKitButton), 'UiKitButton/reorder_save'),
    ]);
    tester.view.physicalSize = const Size(393, 700);
    await tester.pumpAndSettle();
    final toolbarLabel = find.text('LEGS & GLUTES · 7 EXERCISES');
    final top = tester.getRect(toolbarLabel);
    final button = tester.getRect(find.byType(UiKitButton));
    final scroll = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
    expect(scroll.maxScrollExtent, greaterThan(0));
    scroll.jumpTo(scroll.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(tester.getRect(toolbarLabel), top);
    expect(tester.getRect(find.byType(UiKitButton)), button);
    expect(tester.getRect(find.text('Stretching')).bottom, lessThan(button.top));
  });
}
