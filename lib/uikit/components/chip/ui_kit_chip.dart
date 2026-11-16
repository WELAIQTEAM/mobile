import 'dart:ui';

import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

enum UiKitChipVariant { card, dark }

class UiKitChip extends StatelessWidget {
  const UiKitChip({
    super.key,
    required this.label,
    this.variant = UiKitChipVariant.card,
  });

  final String label;
  final UiKitChipVariant variant;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final color = switch (variant) {
      UiKitChipVariant.card => theme.overlay,
      UiKitChipVariant.dark => theme.overlayStrong,
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
        child: ColoredBox(
          color: color,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Text(
              label,
              style: theme.text.s12Muted,
              textAlign: TextAlign.center,
              maxLines: 1,
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Chip')
Widget uiKitChipPreview() {
  return const ColoredBox(
    color: UiKitColors.blueGray950,
    child: Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          UiKitChip(label: '8 exercises'),
          SizedBox(width: 8),
          UiKitChip(label: '50 min', variant: UiKitChipVariant.dark),
        ],
      ),
    ),
  );
}
