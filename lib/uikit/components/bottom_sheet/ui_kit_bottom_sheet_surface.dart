import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitBottomSheet extends StatelessWidget {
  const UiKitBottomSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: UiKitBottomSheetSurface(
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 35),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 21),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(padding: EdgeInsets.only(top: 1), child: UiKitBottomSheetHandle()),
              child,
            ],
          ),
        ),
      ),
    ),
  );
}

class UiKitBottomSheetSurface extends StatelessWidget {
  const UiKitBottomSheetSurface({super.key, required this.child, this.color});

  final Widget child;
  final Color? color;

  @override
  Widget build(BuildContext context) => UiKitGlassPanel.frosted(
    radius: 36,
    blurSigma: 20,
    gradientOpacity: .5,
    tint: (color ?? UiKitTheme.of(context).controlSheetSurface).withValues(alpha: .88),
    innerShadow: UiKitThemeData.glassInnerHighlight,
    shadows: const [BoxShadow(color: Color(0x80000000), offset: Offset(0, -8), blurRadius: 34)],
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
Widget uiKitBottomSheetSurfacePreview() =>
    const SizedBox(width: 393, child: UiKitBottomSheet(child: SizedBox(height: 100)));
