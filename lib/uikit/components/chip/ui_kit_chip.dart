import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/components/ui_kit_preview_background.dart';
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
    this.blur = true,
    this.boundedBlur = false,
  });

  final String label;
  final UiKitChipVariant variant;
  final Widget? icon;
  final bool blur;
  final bool boundedBlur;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final success = variant == UiKitChipVariant.success;
    final selected = variant == UiKitChipVariant.outlined;
    final labelStyle = success
        ? theme.type.overline.success
        : selected
        ? theme.type.caption.accent
        : theme.type.caption.main;
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[icon!, const SizedBox(width: 6)],
        Text(success ? label.toUpperCase() : label, style: labelStyle, maxLines: 1),
      ],
    );
    final padding = EdgeInsets.symmetric(horizontal: 13, vertical: success ? 4 : 9);
    if (variant == UiKitChipVariant.card || variant == UiKitChipVariant.glass) {
      return UiKitGlassPanel.frosted(
        radius: 100,
        blurSigma: blur ? 12 : 0,
        boundedBlur: boundedBlur,
        padding: padding,
        innerShadow: theme.glassHighlight,
        child: content,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: selected
            ? theme.colors.bgAccentSubtle
            : success
            ? theme.colors.bgControl
            : theme.colors.bgOverlay,
        border: selected ? Border.all(color: theme.colors.borderAccent) : null,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Padding(padding: padding, child: content),
    );
  }
}

@Preview(name: 'Chip')
Widget uiKitChipPreview() {
  return const UiKitPreviewBackground(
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
