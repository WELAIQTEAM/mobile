import 'dart:convert';
import 'dart:ui' as ui;

import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const enabled = bool.fromEnvironment('UIKIT_TYPOGRAPHY');
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Bundled families resolve to the intended outlines at the design weights', () async {
    final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
    final faces = <(String, String, FontWeight)>[];
    for (final entry in manifest) {
      final family = entry['family'] as String;
      final loader = FontLoader(family);
      for (final font in entry['fonts']) {
        final path = font['asset'] as String;
        loader.addFont(rootBundle.load(path));
        if (path.startsWith('assets/fonts/') && font['weight'] != null) {
          final weight = FontWeight.values.firstWhere((w) => w.value == font['weight']);
          final alias = 'audit-$family-${weight.value}';
          await (FontLoader(alias)..addFont(rootBundle.load(path))).load();
          faces.add((family, alias, weight));
        }
      }
      await loader.load();
    }
    for (final (family, alias, weight) in faces) {
      expect(await _glyphs(family, weight), await _glyphs(alias, weight), reason: '$family at $weight');
    }
    final semibold = await _glyphs(FontFamily.onest, FontWeight.w600);
    expect(semibold, await _glyphs(FontFamily.onest, FontWeight.w400, axis: 600));
    expect(semibold, isNot(await _glyphs(FontFamily.onest, FontWeight.w400)));
    expect(await _glyphs(FontFamily.sora, FontWeight.w600), isNot(await _glyphs(FontFamily.sora, FontWeight.w400)));
  }, skip: !enabled);
}

Future<Uint8List> _glyphs(String family, FontWeight weight, {double? axis}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final painter = TextPainter(
    textDirection: TextDirection.ltr,
    text: TextSpan(
      text: 'Legs 012345',
      style: TextStyle(
        fontFamily: family,
        fontSize: 24,
        fontWeight: weight,
        fontVariations: axis == null ? null : [ui.FontVariation('wght', axis)],
        color: Colors.white,
      ),
    ),
  )..layout();
  painter.paint(canvas, Offset.zero);
  painter.dispose();
  final picture = recorder.endRecording();
  final image = await picture.toImage(200, 40);
  try {
    return (await image.toByteData())!.buffer.asUint8List();
  } finally {
    image.dispose();
    picture.dispose();
  }
}
