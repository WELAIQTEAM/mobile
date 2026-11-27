import 'package:fitai/gen/assets.gen.dart';
import '../scenes/welcome_scene.dart';
import 'design_golden_binding.dart';

import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DesignGoldenBinding();
  testWidgets('FirstOpen at the design viewport', (tester) async {
    final original = goldenFileComparator;
    goldenFileComparator = DesignGoldenComparator('welcome_golden_test.dart');
    addTearDown(() => goldenFileComparator = original);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = welcomeSize;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final (family, asset) in [
      ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
      (FontFamily.onest, 'assets/fonts/Onest.ttf'),
      (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
    final scene = welcomeScene();
    await tester.pumpWidget(
      MaterialApp(
        home: RepaintBoundary(key: const ValueKey('welcome'), child: scene),
      ),
    );
    await tester.runAsync(
      () => precacheImage(Assets.uikit.welcomeCoach.provider(), tester.element(find.byWidget(scene))),
    );
    await tester.pumpAndSettle();
    final root = find.byKey(const ValueKey('welcome'));
    await expectLater(root, matchesGoldenFile('goldens/pages/FirstOpenPage/welcome.png'));
  });
}
