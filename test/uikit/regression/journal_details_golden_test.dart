import '../scenes/overview_design_scene.dart';
import 'dart:convert';
import 'dart:io';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import '../scenes/journal_details_scene.dart';
import 'design_golden_binding.dart';

void main() {
  DesignGoldenBinding();
  for (final scenario in ['review', 'history', 'edited']) {
    testWidgets('Workout journal $scenario', (tester) async {
      final original = goldenFileComparator;
      goldenFileComparator = DesignGoldenComparator('journal_details_golden_test.dart');
      addTearDown(() => goldenFileComparator = original);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = journalDetailsSize(scenario);
      addTearDown(tester.view.reset);
      for (final (family, asset) in [
        ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
        (FontFamily.onest, 'assets/fonts/Onest.ttf'),
        (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
      ]) {
        await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
      }
      final images =
          jsonDecode(File('test/uikit/scenes/overview_photos.json').readAsStringSync()) as Map<String, dynamic>;
      final scene = await tester.runAsync(() => journalDetailsScene(overviewPhotos(images), scenario));
      const key = ValueKey('completion');
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(key: key, child: scene!),
        ),
      );
      await tester.pumpAndSettle();
      if (scenario == 'edited') await editJournalScene(tester);
      await expectLater(find.byKey(key), matchesGoldenFile('goldens/pages/WorkoutJournalDetailsPage/$scenario.png'));
    });
  }
}
