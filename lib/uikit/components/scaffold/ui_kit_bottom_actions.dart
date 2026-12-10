import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

/// Fixed screen actions with a fade over the scrolling content above them.
class UiKitBottomActions extends StatelessWidget {
  const UiKitBottomActions({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 20),
  });

  final Widget child;
  final Color? color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final surface = color ?? UiKitTheme.of(context).colors.bgMain;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IgnorePointer(
          child: SizedBox(
            height: 48,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [surface.withValues(alpha: 0), surface],
                ),
              ),
            ),
          ),
        ),
        ColoredBox(
          color: surface,
          child: SafeArea(
            top: false,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ],
    );
  }
}

@Preview(name: 'Bottom actions')
Widget bottomActionsPreview() => MaterialApp(
  home: Scaffold(
    bottomNavigationBar: UiKitBottomActions(
      child: UiKitButton(label: 'Save', onPressed: () {}),
    ),
  ),
);
