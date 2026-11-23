import 'dart:convert';

import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/features/home/home/home_featured_workout_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'local_uikit_goldens.dart';

const _enabled = bool.fromEnvironment('UIKIT_GOLDENS');
const _frameKey = Key('today-card-frame');
const _families = {'BarlowCondensed', 'RobotoCondensed', 'Sora', 'Manrope', 'MaterialIcons'};

void main() {
  if (_enabled) _TodayCardTestBinding();

  testWidgets('Today card with the Figma workout data', (tester) async {
    await tester.runAsync(() async {
      final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List<dynamic>;
      for (final entry in manifest.cast<Map<String, dynamic>>()) {
        final family = entry['family'] as String;
        if (!_families.contains(family)) continue;
        final loader = FontLoader(family);
        for (final font in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
          loader.addFont(rootBundle.load(font['asset'] as String));
        }
        await loader.load();
      }
      await LiquidGlassWidgets.initialize(enablePerformanceMonitor: false, warmUpMode: GlassWarmUpMode.never);
    });

    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 623);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      LiquidGlassWidgets.wrap(
        brightnessResolver: Theme.maybeBrightnessOf,
        child: MaterialApp(
          theme: fitTheme(),
          debugShowCheckedModeBanner: false,
          home: RepaintBoundary(
            key: _frameKey,
            child: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.only(left: 16, top: 18, right: 16),
                child: HomeFeaturedWorkoutCard(
                  tag: 'TUE · RECOMMENDED',
                  title: 'LEGS & GLUTES',
                  summary: '50 min · 8 exercises · Gym',
                  exercises: const [
                    (name: 'Cat-cow', detail: 'Warm-up'),
                    (name: 'Romanian deadlift', detail: '4 × 8'),
                    (name: 'Hip thrust', detail: '4 × 10'),
                    (name: 'Bulgarian split squat', detail: '3 × 10 / leg'),
                    (name: 'Cable kickback', detail: '3 × 12'),
                    (name: 'Lying leg curl', detail: '3 × 12'),
                    (name: 'Abductor machine', detail: '3 × 15'),
                    (name: 'Standing calf raise', detail: '3 × 15'),
                  ],
                  actionLabel: 'START WORKOUT',
                  onPressed: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectUIKitGolden(find.byKey(_frameKey), 'today_card');
  }, skip: !_enabled);
}

class _TodayCardTestBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}
