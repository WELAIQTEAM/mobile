import 'package:fitai/features/profile/profile/profile_components.dart';
import 'dart:convert';
import 'dart:io';
import '../scenes/profile_scene.dart';
import 'design_golden_binding.dart';

import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  DesignGoldenBinding();
  for (final multiple in [false, true]) {
    final scenario = multiple ? 'profile_multiple' : 'profile';
    testWidgets('$scenario at the design viewport', (tester) async {
      final original = goldenFileComparator;
      goldenFileComparator = DesignGoldenComparator('profile_golden_test.dart');
      addTearDown(() => goldenFileComparator = original);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = multiple ? profileMultipleSize : profileSize;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final (family, asset) in [
        ('MaterialIcons', 'fonts/MaterialIcons-Regular.otf'),
        (FontFamily.onest, 'assets/fonts/Onest.ttf'),
        (FontFamily.firaSansExtraCondensed, 'assets/fonts/FiraSansExtraCondensed-ExtraBold.ttf'),
      ]) {
        await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
      }
      final fixture = jsonDecode(File('test/uikit/scenes/profile_photo.json').readAsStringSync());
      final photo = MemoryImage(base64Decode(fixture['portrait'] as String));
      final scene = profileScene(photo, multiple: multiple);
      await tester.pumpWidget(
        MaterialApp(
          home: RepaintBoundary(key: const ValueKey('profile'), child: scene),
        ),
      );
      await tester.runAsync(
        () => precacheImage(photo, tester.element(find.byWidget(scene))),
      );
      await tester.pumpAndSettle();
      final root = find.byKey(const ValueKey('profile'));
      await expectLater(root, matchesGoldenFile('goldens/pages/ProfilePage/$scenario.png'));
      if (multiple) {
        await compareComponents(tester, root, [(find.byType(ProfileProgramCard), 'ProfileProgramCard/multiple')]);
        return;
      }
      await compareComponents(tester, root, [
        (find.byType(ProfileHeader), 'ProfileHeader/member'),
        (find.byType(ProfileProgramCard), 'ProfileProgramCard/active'),
        (find.byType(ProfileSettingsGroup).first, 'ProfileSettingsGroup/connections'),
      ]);
    });
  }
}
