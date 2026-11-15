import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitBottomSheetSurface extends StatelessWidget {
  const UiKitBottomSheetSurface({super.key, required this.child, this.color});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
    child: ColoredBox(color: color ?? UiKitTheme.of(context).sheetSurface, child: child),
  );
}

class UiKitBottomSheetHandle extends StatelessWidget {
  const UiKitBottomSheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      margin: const EdgeInsets.only(top: 8, bottom: 15),
      width: 32,
      height: 3,
      decoration: BoxDecoration(color: UiKitTheme.of(context).dragHandle, borderRadius: BorderRadius.circular(100)),
    ),
  );
}

@Preview(name: 'Bottom sheet surface')
Widget uiKitBottomSheetSurfacePreview() => const SizedBox(
  width: 377,
  child: UiKitBottomSheetSurface(child: Column(mainAxisSize: MainAxisSize.min, children: [
    UiKitBottomSheetHandle(),
    SizedBox(height: 100),
  ])),
);
