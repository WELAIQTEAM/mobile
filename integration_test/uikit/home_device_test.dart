import 'dart:io';

import 'package:fitai/gen/assets.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../../test/uikit/scenes/home_design_scene.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Capture the home design on the device compositor', (tester) async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    final offset = ValueNotifier<double>(0);
    addTearDown(offset.dispose);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: LayoutBuilder(
          builder: (context, bounds) {
            final scale = bounds.maxWidth / homeDesignSize.width;
            return ClipRect(
              child: OverflowBox(
                alignment: Alignment.topLeft,
                minWidth: homeDesignSize.width,
                maxWidth: homeDesignSize.width,
                minHeight: homeDesignSize.height,
                maxHeight: homeDesignSize.height,
                child: ValueListenableBuilder<double>(
                  valueListenable: offset,
                  builder: (_, y, child) => Transform(
                    alignment: Alignment.topLeft,
                    transform: Matrix4.diagonal3Values(scale, scale, 1)..translateByDouble(0, -y, 0, 1),
                    child: child,
                  ),
                  child: MediaQuery(
                    data: const MediaQueryData(size: homeDesignSize),
                    child: const HomeDesignScene(),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    await precacheImage(Assets.home.coach.provider(), tester.element(find.byType(HomeDesignScene)));
    await tester.pumpAndSettle();
    if (Platform.isAndroid) await binding.convertFlutterSurfaceToImage();
    final view = tester.view;
    final visibleHeight = view.physicalSize.height * homeDesignSize.width / view.physicalSize.width;
    final offsets = <double>[0];
    while (offsets.last + visibleHeight < homeDesignSize.height) {
      offsets.add((offsets.last + visibleHeight - 32).clamp(0, homeDesignSize.height - visibleHeight));
    }
    binding.reportData ??= {};
    binding.reportData!.addAll({
      'offsets': offsets,
      'dpr': view.devicePixelRatio,
      'physicalWidth': view.physicalSize.width,
      'textScale': 1,
      'os': Platform.operatingSystemVersion,
    });
    for (var i = 0; i < offsets.length; i++) {
      offset.value = offsets[i];
      await tester.pumpAndSettle();
      await binding.takeScreenshot('home_$i');
    }
  });
}
