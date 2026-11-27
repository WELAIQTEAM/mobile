import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

class UiKitPanel extends StatelessWidget {
  const UiKitPanel({super.key, required this.child, this.highlighted = false});
  final Widget child;
  final bool highlighted;
  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    return Material(
      color: colors.bgSecondary,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: highlighted ? colors.borderAccent : colors.borderMain),
      ),
      child: child,
    );
  }
}

@Preview(name: 'Panel')
Widget uiKitPanelPreview() => const UiKitPanel(child: SizedBox(width: 300, height: 65));
