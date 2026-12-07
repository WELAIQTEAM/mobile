import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

Future<void> captureDesign(
  WidgetTester tester,
  IntegrationTestWidgetsFlutterBinding binding, {
  required Widget scene,
  required Size size,
  required String scenario,
  required List<ImageProvider> images,
  Future<void> Function(WidgetTester)? prepare,
  bool prepareAtBottom = false,
}) async {
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  final offset = ValueNotifier<double>(0);
  addTearDown(offset.dispose);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LayoutBuilder(
        builder: (context, bounds) {
          final scale = bounds.maxWidth / size.width;
          return ClipRect(
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: size.width,
              maxWidth: size.width,
              minHeight: size.height,
              maxHeight: size.height,
              child: ValueListenableBuilder<double>(
                valueListenable: offset,
                builder: (_, y, child) => Transform(
                  alignment: Alignment.topLeft,
                  transform: Matrix4.diagonal3Values(scale, scale, 1)..translateByDouble(0, -y, 0, 1),
                  child: child,
                ),
                child: MediaQuery(
                  data: MediaQueryData(size: size),
                  child: scene,
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
  final context = tester.element(find.byWidget(scene));
  await Future.wait(images.map((image) => precacheImage(image, context)));
  await tester.pumpAndSettle();
  if (prepareAtBottom) {
    final view = tester.view.physicalSize;
    offset.value = (size.height - view.height * size.width / view.width).clamp(0, size.height);
    await tester.pumpAndSettle();
  }
  await prepare?.call(tester);
  if (prepareAtBottom) {
    offset.value = 0;
    await tester.pumpAndSettle();
  }
  if (Platform.isAndroid) await binding.convertFlutterSurfaceToImage();
  final view = tester.view;
  final visibleHeight = view.physicalSize.height * size.width / view.physicalSize.width;
  final offsets = <double>[0];
  while (offsets.last + visibleHeight < size.height) {
    offsets.add((offsets.last + visibleHeight - 32).clamp(0, size.height - visibleHeight));
  }
  binding.reportData ??= {};
  binding.reportData!.addAll({
    'offsets': offsets,
    'dpr': view.devicePixelRatio,
    'physicalWidth': view.physicalSize.width,
    'sceneHeight': size.height,
    'textScale': 1,
    'os': Platform.operatingSystemVersion,
    'buildMode': kProfileMode ? 'profile' : 'debug',
  });
  for (var i = 0; i < offsets.length; i++) {
    offset.value = offsets[i];
    await tester.pumpAndSettle();
    await binding.takeScreenshot('${scenario}_$i');
  }
}
