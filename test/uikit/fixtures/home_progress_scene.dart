import 'dart:io';

import 'package:fitai/core/navigation/main_navigation_shell.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/features/progress/presentation/progress_loading.dart';
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const auditFrame = Key('full-home-progress-audit');

Future<void> pumpAuditPage(
  WidgetTester tester, {
  required Widget page,
  required Size size,
  int? navigationIndex,
  bool animating = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.padding = const FakeViewPadding(top: 44, bottom: 34);
  addTearDown(tester.view.resetPadding);
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final status = MemoryImage(File('test/uikit/fixtures/home_status_bar.png').readAsBytesSync());
  await tester.pumpWidget(const MaterialApp(home: SizedBox()));
  final context = tester.element(find.byType(SizedBox).last);
  await tester.runAsync(() => precacheImage(status, context));

  const branches = ['home', 'journal', 'progress', 'profile'];
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: navigationIndex == null ? '/detail' : '/${branches[navigationIndex]}',
    routes: [
      if (navigationIndex == null)
        GoRoute(path: '/detail', builder: (_, _) => page)
      else
        StatefulShellRoute.indexedStack(
          builder: (_, _, shell) => MainNavigationShell(navigationShell: shell),
          branches: [
            for (final (index, name) in branches.indexed)
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/$name',
                    name: name,
                    builder: (_, _) => index == navigationIndex ? page : const SizedBox(),
                  ),
                ],
              ),
          ],
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      routerConfig: router,
      theme: fitTheme(),
      debugShowCheckedModeBanner: false,
      builder: (_, child) => RepaintBoundary(
        key: auditFrame,
        child: Stack(
          fit: StackFit.expand,
          children: [
            child!,
            Positioned(top: 0, left: 0, right: 0, height: 44, child: Image(image: status)),
            Positioned(
              bottom: 7,
              left: (size.width - 134) / 2,
              width: 134,
              height: 5,
              child: DecoratedBox(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(3)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (animating) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  } else {
    await tester.pumpAndSettle();
  }
}

Future<void> flattenAuditPanels(WidgetTester tester, int count) async {
  final surfaces = find.byType(UiKitGradientSurface);
  expect(surfaces, findsNWidgets(count));
  final elements = surfaces.evaluate().toList();
  Finder surface(Element element) => find.byElementPredicate((other) => identical(other, element));
  final chart = find.byType(ProgressChartUpdating);
  if (chart.evaluate().isNotEmpty) {
    final shadow = find.descendant(of: chart, matching: find.byType(DecoratedBox)).first;
    final render = tester.renderObject<RenderDecoratedBox>(shadow);
    expect((render.decoration as BoxDecoration).boxShadow, isNotEmpty);
    render.decoration = const BoxDecoration();
  }
  final before = [for (final element in elements) tester.getRect(surface(element))];
  for (final element in elements) {
    final blur = find.descendant(of: surface(element), matching: find.byType(BackdropFilter)).first;
    tester.renderObject<RenderBackdropFilter>(blur).enabled = false;
    final paint = find.descendant(of: blur, matching: find.byType(CustomPaint)).first;
    tester.renderObject<RenderCustomPaint>(paint).painter = const _FlatPanel();
  }
  await tester.pump();
  expect([for (final element in elements) tester.getRect(surface(element))], before);
}

class _FlatPanel extends CustomPainter {
  const _FlatPanel();
  @override
  void paint(Canvas canvas, Size size) => canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xff18150f));
  @override
  bool shouldRepaint(_FlatPanel oldDelegate) => false;
}
