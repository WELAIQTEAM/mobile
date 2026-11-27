import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_blurred_surface.dart';
import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

/// Common navigation bar with a circular back button and optional actions.
@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitAppBar extends StatelessWidget implements PreferredSizeWidget {
  const UiKitAppBar({
    super.key,
    required this.onBack,
    this.showBack = true,
    this.backLabel = 'Назад',
    this.title,
    this.actions = const [],
    this.bottom,
    this.toolbarHeight = kToolbarHeight,
    this.backgroundColor,
    this.blur = false,
    this.tinted = false,
    this.backButton,
    this.leadingWidth,
    this.titleSpacing,
    this.clipBehavior,
  });

  final VoidCallback? onBack;
  final bool showBack;
  final String backLabel;
  final Widget? title;
  final List<Widget> actions;
  final PreferredSizeWidget? bottom;
  final double toolbarHeight;
  final Color? backgroundColor;
  final bool blur;
  final bool tinted;
  final Widget? backButton;
  final double? leadingWidth, titleSpacing;
  final Clip? clipBehavior;

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final appBar = AppBar(
      backgroundColor: backgroundColor ?? theme.transparent,
      toolbarHeight: toolbarHeight,
      clipBehavior: clipBehavior,
      surfaceTintColor: theme.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      titleSpacing: titleSpacing ?? (showBack ? null : 16),
      title: title,
      bottom: bottom,
      leadingWidth: leadingWidth,
      leading: showBack
          ? Center(
              child:
                  backButton ??
                  UiKitIconButton(
                    iconAsset: Assets.uikit.chevronRight.path,
                    label: backLabel,
                    onPressed: onBack,
                    variant: UiKitIconButtonVariant.circle,
                    iconOffset: const Offset(-1, 0),
                  ),
            )
          : null,
      actions: actions.isEmpty
          ? null
          : [
              ...actions,
              const SizedBox(width: 16),
            ],
    );

    if (!blur && !tinted) return appBar;
    return UiKitBlurredSurface(blur: blur, child: appBar);
  }
}
