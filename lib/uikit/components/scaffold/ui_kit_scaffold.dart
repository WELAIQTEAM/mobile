import 'package:fitai/uikit/components/scaffold/ui_kit_bottom_actions.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

/// Supplies the space occupied by system UI and surrounding navigation.
/// The body decides where to apply these insets. A local bottom navigation bar
/// contributes its measured height when the body extends behind it.
class UiKitScaffold extends StatelessWidget {
  const UiKitScaffold({
    super.key,
    required this.bodyBuilder,
    this.appBar,
    this.bottomNavigationBar,
    this.bottomActions,
    this.extendBody = false,
    this.backgroundColor,
  }) : assert(bottomActions == null || bottomNavigationBar == null);

  final Widget Function(BuildContext context, EdgeInsets insets) bodyBuilder;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final UiKitBottomActions? bottomActions;
  final bool extendBody;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final bar = bottomActions ?? bottomNavigationBar;
    final behindBar = bottomActions != null || extendBody;
    final padding = MediaQuery.paddingOf(context);
    final insets = EdgeInsets.only(
      left: padding.left,
      top: padding.top + (appBar?.preferredSize.height ?? 0),
      right: padding.right,
      bottom: bar == null ? padding.bottom : 0,
    );

    final scaffold = Scaffold(
      backgroundColor: backgroundColor ?? UiKitTheme.of(context).colors.bgMain,
      extendBody: behindBar,
      extendBodyBehindAppBar: appBar != null,
      appBar: appBar,
      bottomNavigationBar: bar,
      body: Builder(
        builder: (context) => bodyBuilder(
          context,
          behindBar && bar != null ? insets.copyWith(bottom: MediaQuery.paddingOf(context).bottom) : insets,
        ),
      ),
    );
    if (bottomActions == null) return scaffold;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: keyboard),
      child: MediaQuery.removeViewInsets(context: context, removeBottom: true, child: scaffold),
    );
  }
}
