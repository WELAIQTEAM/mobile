import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../scenes/home_design_scene.dart';

void main() {
  testWidgets('Home at the design viewport', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = homeDesignSize;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final (family, asset) in [
      (FontFamily.onest, 'assets/fonts/Onest.ttf'),
      (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
    ]) {
      await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
    }
    await tester.pumpWidget(
      const MaterialApp(
        home: RepaintBoundary(key: ValueKey('home'), child: HomeDesignScene()),
      ),
    );
    await tester.runAsync(
      () => precacheImage(Assets.home.coach.provider(), tester.element(find.byType(HomeDesignScene))),
    );
    await tester.pumpAndSettle();
    await expectLater(find.byKey(const ValueKey('home')), matchesGoldenFile('goldens/pages/HomePage/home.png'));
  });
}
