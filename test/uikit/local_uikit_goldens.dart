import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/rendering.dart' show OffsetLayer, RenderRepaintBoundary;
import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter_test/flutter_test.dart';

Future<void> expectUIKitGolden(Finder finder, String name, {Rect? region}) async {
  final original = goldenFileComparator as LocalFileComparator;
  goldenFileComparator = _UIKitGoldenComparator(original.basedir.resolve('.goldens/golden_test.dart'));
  addTearDown(() => goldenFileComparator = original);

  final suffix = autoUpdateGoldenFiles ? 'flutter' : 'figma';
  final matcher = matchesGoldenFile('${name}_$suffix.png');
  if (region == null) {
    await expectLater(finder, matcher);
  } else {
    final boundary = finder.evaluate().single.renderObject! as RenderRepaintBoundary;
    final image = await (boundary.debugLayer! as OffsetLayer).toImage(region);
    try {
      await expectLater(image, matcher);
    } finally {
      image.dispose();
    }
  }
}

class _UIKitGoldenComparator extends LocalFileComparator {
  _UIKitGoldenComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final figmaBytes = await getGoldenBytes(golden);
    await _writeComparison(_componentName(golden), Uint8List.fromList(figmaBytes), imageBytes);

    final result = await GoldenFileComparator.compareLists(imageBytes, figmaBytes);
    try {
      if (result.passed) return true;
      throw FlutterError(await generateFailureOutput(result, golden, basedir));
    } finally {
      result.dispose();
    }
  }

  Future<void> _writeComparison(String name, Uint8List figmaBytes, Uint8List flutterBytes) async {
    final figma = await _decodePng(figmaBytes);
    Image? flutter;
    Picture? picture;
    Image? comparison;
    try {
      flutter = await _decodePng(flutterBytes);
      const gap = 12;
      final right = figma.width + gap;
      final recorder = PictureRecorder();
      final paint = Paint();
      Canvas(recorder)
        ..drawColor(const Color(0xFF34383C), BlendMode.src)
        ..drawImage(figma, Offset.zero, paint)
        ..drawImage(flutter, Offset(right.toDouble(), 0), paint);
      picture = recorder.endRecording();
      comparison = await picture.toImage(right + flutter.width, math.max(figma.height, flutter.height));
      await _writePng(basedir.resolve('${name}_comparison.png'), comparison);
    } finally {
      comparison?.dispose();
      picture?.dispose();
      flutter?.dispose();
      figma.dispose();
    }
  }

  @override
  Future<String> generateFailureOutput(
    ComparisonResult result,
    Uri golden,
    Uri basedir, {
    String key = '',
  }) async {
    final message = 'Golden "$golden": ${result.error}';
    final diffs = result.diffs;
    if (diffs == null) return message;

    final name = _componentName(golden);
    const outputs = {'testImage': 'flutter', 'isolatedDiff': 'diff', 'maskedDiff': 'diff_overlay'};
    for (final entry in outputs.entries) {
      await _writePng(basedir.resolve('${name}_${entry.value}.png'), diffs[entry.key]!);
    }
    return '$message\nComparison images: ${basedir.toFilePath()}';
  }
}

String _componentName(Uri golden) => golden.pathSegments.last.replaceFirst(RegExp(r'_figma\.png$'), '');

Future<Image> _decodePng(Uint8List bytes) async {
  final codec = await instantiateImageCodec(bytes);
  try {
    return (await codec.getNextFrame()).image;
  } finally {
    codec.dispose();
  }
}

Future<void> _writePng(Uri destination, Image image) async {
  final data = (await image.toByteData(format: ImageByteFormat.png))!;
  await File.fromUri(destination).writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
}
