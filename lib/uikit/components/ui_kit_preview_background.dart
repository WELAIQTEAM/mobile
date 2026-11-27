import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widgets.dart';

class UiKitPreviewBackground extends StatelessWidget {
  const UiKitPreviewBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(color: UiKitTheme.of(context).colors.bgMain, child: child);
}
