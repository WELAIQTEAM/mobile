import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

class DesignGoldenComparator extends LocalFileComparator {
  DesignGoldenComparator(String test) : super(Uri.base.resolve('test/uikit/regression/$test'));

  @override
  File getFailureFile(String failure, Uri golden, Uri basedir) {
    final name = switch (failure) {
      'testImage' => 'actual',
      'isolatedDiff' => 'diff',
      _ => failure,
    };
    final scenario = golden.path.replaceFirst('goldens/', '').replaceFirst(RegExp(r'\.png$'), '');
    return File('build/uikit-goldens/regression/$scenario/$name.png');
  }
}

class DesignGoldenBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}

Future<void> compareComponents(WidgetTester tester, Finder root, List<(Finder, String)> components) async {
  final page = await tester.renderObject<RenderRepaintBoundary>(root).toImage();
  addTearDown(page.dispose);
  for (final (finder, scenario) in components) {
    final bounds = tester.getRect(finder);
    final recorder = ui.PictureRecorder();
    Canvas(recorder).drawImageRect(page, bounds, Offset.zero & bounds.size, Paint());
    final picture = recorder.endRecording();
    final component = await picture.toImage(bounds.width.ceil(), bounds.height.ceil());
    picture.dispose();
    try {
      await expectLater(component, matchesGoldenFile('goldens/components/$scenario.png'));
    } finally {
      component.dispose();
    }
  }
}
