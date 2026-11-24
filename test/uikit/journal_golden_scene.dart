import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/uikit/components/blur/ui_kit_blurred_surface.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';
import 'package:flutter/rendering.dart';

import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class JournalGoldenBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}

const journalFrame = Key('journal golden frame');

Future<void> loadJournalGoldenFonts() async {
  for (final entry in jsonDecode(await rootBundle.loadString('FontManifest.json'))) {
    final loader = FontLoader(entry['family'] as String);
    for (final font in entry['fonts']) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

Future<void> pumpJournalFrame(WidgetTester tester, double height, Widget page) async {
  final size = Size(393, height);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final image = MemoryImage(File('test/uikit/fixtures/workout_status_bar.png').readAsBytesSync());
  await tester.pumpWidget(const MaterialApp(home: SizedBox()));
  await tester.runAsync(() => precacheImage(image, tester.element(find.byType(SizedBox).last)));
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: fitTheme(),
      builder: (_, child) => MediaQuery(
        data: MediaQueryData(size: size, padding: const EdgeInsets.only(top: 44, bottom: 34)),
        child: RepaintBoundary(
          key: journalFrame,
          child: Stack(
            fit: StackFit.expand,
            children: [
              child!,
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 44,
                child: IgnorePointer(child: Image(image: image)),
              ),
              Positioned(
                bottom: 7,
                left: 129.5,
                width: 134,
                height: 5,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(3)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      home: page,
    ),
  );
}

const _flatColor = Color(0xff18150f);
const _flatGradient = LinearGradient(colors: [_flatColor, _flatColor]);

class _FlatPainter extends CustomPainter {
  const _FlatPainter();
  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(Offset.zero & size, Paint()..color = _flatColor);
  @override
  bool shouldRepaint(_FlatPainter oldDelegate) => false;
}

Future<void> flattenJournalMaterials(WidgetTester tester) async {
  // Rebuild only the frosted sheet material with the same child, clip and padding.
  // The modal barrier remains a separate layer underneath it.
  final elements = find.byType(UiKitGlassPanel).evaluate().toList();
  for (final e in elements) {
    final original = e.widget as UiKitGlassPanel;
    final bounds = tester.getRect(find.byElementPredicate((candidate) => identical(candidate, e)));
    e.owner!.buildScope(
      e,
      () => e.update(
        UiKitGlassPanel.frosted(
          key: original.key,
          radius: original.radius,
          padding: original.padding,
          tint: _flatColor,
          blurSigma: 0,
          fill: _flatGradient,
          rim: _flatGradient,
          child: original.child,
        ),
      ),
    );
    await tester.pump();
    expect(tester.getRect(find.byElementPredicate((candidate) => identical(candidate, e))), bounds);
  }
  final surfaces = find.byType(UiKitGradientSurface);
  final rects = [
    for (final e in surfaces.evaluate())
      tester.getRect(find.byElementPredicate((candidate) => identical(candidate, e))),
  ];
  for (final e in surfaces.evaluate()) {
    final item = find.byElementPredicate((candidate) => identical(candidate, e));
    // The primary Stories action has an opaque gold fill in the design.
    if (find.descendant(of: item, matching: find.byTooltip('Stories')).evaluate().isNotEmpty) continue;
    final blur = find.descendant(of: item, matching: find.byType(BackdropFilter)).first;
    tester.renderObject<RenderBackdropFilter>(blur).enabled = false;
    tester
            .renderObject<RenderCustomPaint>(find.descendant(of: blur, matching: find.byType(CustomPaint)).first)
            .painter =
        const _FlatPainter();
  }
  final nav = find.byType(UiKitBottomNavigation);
  if (nav.evaluate().isNotEmpty) {
    final blur = find.descendant(of: nav, matching: find.byType(UiKitBlurredSurface)).first;
    final filter = find.descendant(of: blur, matching: find.byType(BackdropFilter)).first;
    tester.renderObject<RenderBackdropFilter>(filter).enabled = false;
    final decor = find.descendant(of: blur, matching: find.byType(DecoratedBox)).first;
    tester.renderObject<RenderDecoratedBox>(decor).decoration = const BoxDecoration(color: _flatColor);
    // Remove the material rim without altering the selected tab's own decoration.
    final rim = find.descendant(of: blur, matching: find.byType(DecoratedBox)).at(1);
    tester.renderObject<RenderDecoratedBox>(rim).decoration = const BoxDecoration();
  }
  await tester.pump();
  expect([
    for (final e in surfaces.evaluate())
      tester.getRect(find.byElementPredicate((candidate) => identical(candidate, e))),
  ], rects);
}

Future<void> cacheJournalMuscleImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (var i = 0; i < 2; i++) {
      final provider = CachedNetworkImageProvider('https://mindoo.ru/static/muscles/${i + 1}.png');
      final bytes = File('test/uikit/fixtures/completion_muscle_$i.png').readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes);
      final image = (await codec.getNextFrame()).image;
      codec.dispose();
      PaintingBinding.instance.imageCache.putIfAbsent(
        provider,
        () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: image))),
      );
    }
  });
}
