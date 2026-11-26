import 'dart:ui' as ui;

import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

void main() => testWidgets('Home glass softens a moving edge underneath the menu', checkHomeNavigationBlur);

Future<void> checkHomeNavigationBlur(WidgetTester tester) async {
  const key = ValueKey('glass');
  Future<List<int>> sampleAt(double edge) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Center(
          child: RepaintBoundary(
            key: key,
            child: SizedBox(
              width: 390,
              height: 100,
              child: Stack(
                children: [
                  const Positioned.fill(child: ColoredBox(color: Colors.black)),
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: edge,
                    right: 0,
                    child: const ColoredBox(color: Colors.white),
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: UiKitBottomNavigation(
                      selectedIndex: 0,
                      onSelected: (_) {},
                      destinations: const [
                        UiKitNavigationDestination(label: 'Workout', icon: UiKitNavigationIcon.workouts),
                        UiKitNavigationDestination(label: 'Journal', icon: UiKitNavigationIcon.journal),
                        UiKitNavigationDestination(label: 'Progress', icon: UiKitNavigationIcon.progress),
                        UiKitNavigationDestination(label: 'Profile', icon: UiKitNavigationIcon.profile),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
    return (await tester.runAsync(() async {
      final image = await boundary.toImage();
      try {
        final pixels = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        return [
          for (final x in [168, 183, 184, 200]) pixels.getUint8(4 * (44 * image.width + x)),
        ];
      } finally {
        image.dispose();
      }
    }))!;
  }

  final edge = await sampleAt(184);
  expect(edge[1], greaterThan(edge.first + 12));
  expect(edge[2], lessThan(edge.last - 12));
  final shifted = await sampleAt(208);
  expect(shifted[1], lessThan(edge[1] - 12));
}
