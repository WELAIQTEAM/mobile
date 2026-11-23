import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'local_uikit_goldens.dart';

const _enabled = bool.fromEnvironment('UIKIT_GOLDENS');
const _sceneSize = Size(320, 160);
const _sceneKey = Key('glass-panel-scene');

void main() {
  testWidgets(
    'glass panel over a high-contrast backdrop',
    (tester) async {
      await tester.runAsync(
        () => LiquidGlassWidgets.initialize(
          enablePerformanceMonitor: false,
          warmUpMode: GlassWarmUpMode.never,
        ),
      );

      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = _sceneSize;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        LiquidGlassWidgets.wrap(
          brightnessResolver: Theme.maybeBrightnessOf,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData.dark(),
            home: const RepaintBoundary(
              key: _sceneKey,
              child: _GlassPanelScene(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await expectUIKitGolden(find.byKey(_sceneKey), 'glass_panel');
    },
    skip: !_enabled,
  );
}

class _GlassPanelScene extends StatelessWidget {
  const _GlassPanelScene();

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff182137), Color(0xff182137), Color(0xffe96b45), Color(0xfff6c975)],
            stops: [0, 0.45, 0.45, 1],
          ),
        ),
      ),
      const Positioned.fill(
        top: 78,
        bottom: 78,
        child: ColoredBox(color: Color(0xfff7f4ed)),
      ),
      const Center(child: UiKitGlassPanel(child: SizedBox(width: 200, height: 88))),
    ],
  );
}
