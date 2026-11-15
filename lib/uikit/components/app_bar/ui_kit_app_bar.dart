import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:flutter/material.dart';

/// Common navigation bar with a circular back button and optional actions.
class UiKitAppBar extends StatelessWidget implements PreferredSizeWidget {
  const UiKitAppBar({
    super.key,
    required this.onBack,
    this.backLabel = 'Назад',
    this.title,
    this.actions = const [],
    this.backgroundColor = Colors.transparent,
  });

  final VoidCallback? onBack;
  final String backLabel;
  final Widget? title;
  final List<Widget> actions;
  final Color backgroundColor;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    backgroundColor: backgroundColor,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    automaticallyImplyLeading: false,
    title: title,
    leading: Padding(
      padding: const EdgeInsets.only(left: 16),
      child: Center(
        child: UiKitIconButton(
          iconAsset: 'assets/uikit/chevron_right.svg',
          label: backLabel,
          onPressed: onBack,
          variant: UiKitIconButtonVariant.circle,
          iconOffset: const Offset(-1, 0),
        ),
      ),
    ),
    actions: actions.isEmpty
        ? null
        : [
            ...actions,
            const SizedBox(width: 16),
          ],
  );
}
