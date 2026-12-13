import 'dart:convert';
import 'dart:io';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import '../scenes/overview_design_scene.dart';
import '../scenes/replacement_scene.dart';
import 'design_golden_binding.dart';

void main() {
  DesignGoldenBinding();
  testWidgets('Exercise replacement states', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('replacement_golden_test.dart');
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
      {
        for (final file in ['overview', 'replacement'])
          ...jsonDecode(File('test/uikit/scenes/${file}_photos.json').readAsStringSync()) as Map<String, dynamic>,
      },
    );

    const key = ValueKey('replacement-boundary');
    for (final scenario in replacementScenarios) {
      final scene = replacementScene(photos, scenario);
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(
            key: key,
            child: KeyedSubtree(key: ValueKey(scenario), child: scene),
          ),
        ),
      );
      await tester.runAsync(() async {
        for (final image in photos.values) {
          await precacheImage(image, tester.element(find.byKey(key)));
        }
      });
      await tester.pumpAndSettle();
      if (scenario == 'search' || scenario == 'empty') {
        await tester.showKeyboard(find.byType(TextField));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
      }
      await expectLater(find.byKey(key), matchesGoldenFile('goldens/pages/WorkoutReplaceExercisePage/$scenario.png'));
    }
  });
}
