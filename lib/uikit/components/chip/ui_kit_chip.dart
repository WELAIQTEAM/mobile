import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/components/ui_kit_preview_background.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter/widgets.dart';

class UiKitChip extends StatelessWidget {
  const UiKitChip({
    super.key,
    required this.label,
    this.blur = true,
    this.boundedBlur = false,
  });

  final String label;
  final bool blur;
  final bool boundedBlur;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitGlassPanel.frosted(
      radius: 100,
      blurSigma: blur ? 12 : 0,
      boundedBlur: boundedBlur,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      innerShadow: theme.glassHighlight,
      child: Text(label, style: theme.type.caption.main, maxLines: 1),
    );
  }
}

@Preview(name: 'Chip')
Widget uiKitChipPreview() => const UiKitPreviewBackground(child: UiKitChip(label: 'Gym'));
