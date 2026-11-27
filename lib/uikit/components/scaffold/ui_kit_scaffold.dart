import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

/// Supplies the space occupied by system UI and surrounding navigation.
/// The body decides where to apply these insets. A local bottom navigation bar
/// contributes its measured height when the body extends behind it.
@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitScaffold extends StatelessWidget {
  const UiKitScaffold({
    super.key,
    required this.bodyBuilder,
    this.appBar,
    this.bottomNavigationBar,
    this.extendBody = false,
    this.backgroundColor,
    this.resizeToAvoidBottomInset,
  });

  final Widget Function(BuildContext context, EdgeInsets insets) bodyBuilder;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final bool extendBody;
  final Color? backgroundColor;
  final bool? resizeToAvoidBottomInset;

  @override
  Widget build(BuildContext context) {
    final padding = MediaQuery.paddingOf(context);
    final insets = EdgeInsets.only(
      left: padding.left,
      top: padding.top + (appBar?.preferredSize.height ?? 0),
      right: padding.right,
      bottom: bottomNavigationBar == null ? padding.bottom : 0,
    );

    return Scaffold(
      backgroundColor: backgroundColor ?? UiKitTheme.of(context).colors.bgMain,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      extendBody: extendBody,
      extendBodyBehindAppBar: appBar != null,
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      body: Builder(
        builder: (context) => bodyBuilder(
          context,
          extendBody && bottomNavigationBar != null
              ? insets.copyWith(bottom: MediaQuery.paddingOf(context).bottom)
              : insets,
        ),
      ),
    );
  }
}
