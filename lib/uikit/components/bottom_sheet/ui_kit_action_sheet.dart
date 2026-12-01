import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';

class UiKitSheetAction<T> {
  const UiKitSheetAction({
    required this.value,
    required this.label,
    required this.iconAsset,
    this.description,
    this.destructive = false,
    this.enabled = true,
  });

  final T value;
  final String label;
  final String iconAsset;
  final String? description;
  final bool destructive;
  final bool enabled;
}

Future<T?> showUiKitActionSheet<T>({
  required BuildContext context,
  required Widget header,
  required List<UiKitSheetAction<T>> actions,
  bool withChevrons = false,
}) => showUiKitModalBottomSheet<T>(
  context: context,
  backgroundColor: UiKitTheme.of(context).transparent,
  isScrollControlled: true,
  barrierColor: UiKitTheme.of(context).colors.bgOverlay,
  opaqueSheetInsets: withChevrons && UiKitTheme.of(context).colors.bgSecondary.a == 1
      ? UiKitBottomSheet.confirmationOpaqueInsets
      : null,
  waitForDismissal: true,
  barrierBlurSigma: 4,
  builder: (context) => UiKitActionSheet<T>(
    withChevrons: withChevrons,
    header: header,
    actions: actions,
    onSelected: (value) => Navigator.of(context).pop(value),
  ),
);

class UiKitActionSheet<T> extends StatelessWidget {
  const UiKitActionSheet({
    super.key,
    required this.header,
    required this.actions,
    required this.onSelected,
    this.withChevrons = false,
  });

  final bool withChevrons;
  final Widget header;
  final List<UiKitSheetAction<T>> actions;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitBottomSheet(
      color: theme.colors.bgSecondary,
      boundedBlur: true,
      confirmation: withChevrons,
      handleSpacing: withChevrons ? 16 : 20,
      bottomPadding: withChevrons ? 41 : 33,
      blurSigma: withChevrons && theme.colors.bgSecondary.a == 1 ? 0 : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          if (actions.isNotEmpty) ...[
            SizedBox(height: withChevrons ? 16 : 20),
            UiKitSheetActions(actions: actions, onSelected: onSelected, withChevrons: withChevrons),
          ],
        ],
      ),
    );
  }
}

class UiKitSheetActions<T> extends StatelessWidget {
  const UiKitSheetActions({super.key, required this.actions, required this.onSelected, this.withChevrons = false});

  final bool withChevrons;
  final List<UiKitSheetAction<T>> actions;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    if (actions.isEmpty) return const SizedBox.shrink();

    final radius = BorderRadius.circular(withChevrons ? 20 : 24);
    return Material(
      color: theme.colors.bgControl,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        foregroundPainter: UiKitSurfaceRimPainter(
          corners: radius,
          color: theme.colors.borderMain,
        ),
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: Column(
            children: [
              for (var index = 0; index < actions.length; index++)
                UiKitSheetActionTile(
                  action: actions[index],
                  withChevrons: withChevrons,
                  showDivider: index < actions.length - 1,
                  onSelected: onSelected,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class UiKitSheetActionTile<T> extends StatelessWidget {
  const UiKitSheetActionTile({
    super.key,
    required this.action,
    required this.onSelected,
    this.showDivider = false,
    this.withChevrons = false,
  });

  final UiKitSheetAction<T> action;
  final ValueChanged<T> onSelected;
  final bool showDivider, withChevrons;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final iconColor = action.destructive ? theme.colors.textError : theme.colors.textAccent;
    final description = action.description;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: action.enabled ? () => onSelected(action.value) : null,
          child: Opacity(
            opacity: action.enabled ? 1 : .45,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: withChevrons ? 16 : 12, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: action.destructive
                          ? theme.colors.bgError
                          : withChevrons
                          ? theme.colors.bgAccentSubtle
                          : theme.colors.bgControl,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SvgPicture.asset(
                      action.iconAsset,
                      width: 20,
                      height: 20,
                      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          action.label,
                          style: action.destructive ? theme.type.body.error : theme.type.body.main,
                        ),
                        if (description != null) ...[
                          const SizedBox(height: 2),
                          Text(description, style: theme.type.caption.secondary),
                        ],
                      ],
                    ),
                  ),
                  if (withChevrons && !action.destructive) ...[
                    const SizedBox(width: 12),
                    Assets.uikit.iconActionChevron.svg(
                      width: 18,
                      height: 18,
                      colorFilter: ColorFilter.mode(theme.colors.textSecondary, BlendMode.srcIn),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (showDivider) Divider(height: 1, thickness: 1, color: theme.colors.borderMain),
      ],
    );
  }
}

@Preview(name: 'Action bottom sheet')
Widget uiKitActionSheetPreview() => UiKitActionSheet<int>(
  header: const Text('Упражнение'),
  actions: [UiKitSheetAction(value: 1, label: 'Изменить порядок', iconAsset: Assets.uikit.iconActionReorder.path)],
  onSelected: (_) {},
);

@Preview(name: 'Bottom sheet action row')
Widget uiKitSheetActionTilePreview() => Material(
  child: UiKitSheetActionTile(
    action: UiKitSheetAction(value: 1, label: 'Replace exercise', iconAsset: Assets.uikit.iconActionReplace.path),
    onSelected: (_) {},
  ),
);

@Preview(name: 'Bottom sheet action group')
Widget uiKitSheetActionsPreview() => UiKitSheetActions<int>(
  actions: [
    UiKitSheetAction(value: 1, label: 'Replace exercise', iconAsset: Assets.uikit.iconActionReplace.path),
    UiKitSheetAction(
      value: 2,
      label: 'Delete exercise',
      iconAsset: Assets.uikit.iconActionDelete.path,
      destructive: true,
    ),
  ],
  onSelected: (_) {},
);
