import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitBottomSheetSurface extends StatelessWidget {
  const UiKitBottomSheetSurface({super.key, required this.child, this.color});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) => UiKitGlassPanel(
    radius: 36,
    tint: (color ?? const Color(0xFF0F1417)).withValues(alpha: .65),
    borderColor: const Color(0x59FFFFFF),
    child: child,
  );
}

class UiKitBottomSheetHandle extends StatelessWidget {
  const UiKitBottomSheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      margin: const EdgeInsets.only(top: 10, bottom: 20),
      width: 40,
      height: 5,
      decoration: BoxDecoration(color: const Color(0x4DFFFFFF), borderRadius: BorderRadius.circular(100)),
    ),
  );
}

@Preview(name: 'Bottom sheet surface')
Widget uiKitBottomSheetSurfacePreview() => const SizedBox(
  width: 377,
  child: UiKitBottomSheetSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        UiKitBottomSheetHandle(),
        SizedBox(height: 100),
      ],
    ),
  ),
);
