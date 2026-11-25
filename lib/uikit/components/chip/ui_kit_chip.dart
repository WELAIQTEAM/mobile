import 'dart:ui';

import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/theme/ui_kit_colors.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
enum UiKitChipVariant { card, dark, success, glass, outlined }

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitChip extends StatelessWidget {
  const UiKitChip({
    super.key,
    required this.label,
    this.variant = UiKitChipVariant.card,
    this.icon,
  });

  final String label;
  final UiKitChipVariant variant;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    if (variant == UiKitChipVariant.outlined) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: theme.textPrimary.withValues(alpha: .1),
          border: Border.all(color: theme.textPrimary.withValues(alpha: .16)),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[icon!, const SizedBox(width: 4)],
              Text(label, style: theme.text.pillLabel),
            ],
          ),
        ),
      );
    }
    if (variant == UiKitChipVariant.glass) {
      return UiKitGlassPanel.frosted(
        radius: 100,
        blurSigma: 12,
        gradientOpacity: .68,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
        innerShadow: UiKitThemeData.glassInnerHighlight,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[icon!, const SizedBox(width: 4)],
            Text(label, style: theme.text.pillLabel, maxLines: 1),
          ],
        ),
      );
    }
    final color = switch (variant) {
      UiKitChipVariant.card => theme.overlay,
      UiKitChipVariant.dark => theme.overlayStrong,
      UiKitChipVariant.success => theme.successSurface,
      UiKitChipVariant.glass || UiKitChipVariant.outlined => theme.overlay,
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(100),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
        child: ColoredBox(
          color: color,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: variant == UiKitChipVariant.success ? 12 : 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[icon!, const SizedBox(width: 4)],
                Text(
                  label,
                  style: variant == UiKitChipVariant.success
                      ? theme.text.s16.w400.primary.copyWith(color: theme.success)
                      : icon == null
                      ? theme.text.s12Muted
                      : theme.text.s12.w400.primary,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                ),
              ],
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
          UiKitChip(label: 'Gym', variant: UiKitChipVariant.outlined),
          SizedBox(width: 8),
          UiKitChip(label: '50 min', variant: UiKitChipVariant.dark),
          SizedBox(width: 8),
          UiKitChip(label: '50 min', variant: UiKitChipVariant.glass),
        ],
      ),
    ),
  );
}
