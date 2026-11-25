import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/glass/ui_kit_glass_panel.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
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

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
Future<T?> showUiKitActionSheet<T>({
  required BuildContext context,
  required Widget header,
  required List<UiKitSheetAction<T>> actions,
}) => showUiKitModalBottomSheet<T>(
  context: context,
  backgroundColor: Colors.transparent,
  isScrollControlled: true,
  barrierColor: UiKitTheme.of(context).actionSheetBarrier,
  waitForDismissal: true,
  builder: (context) => UiKitActionSheet<T>(
    header: header,
    actions: actions,
    onSelected: (value) => Navigator.of(context).pop(value),
  ),
);

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitActionSheet<T> extends StatelessWidget {
  const UiKitActionSheet({super.key, required this.header, required this.actions, required this.onSelected});

  final Widget header;
  final List<UiKitSheetAction<T>> actions;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => UiKitBottomSheet(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        header,
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 20),
          UiKitSheetActions(actions: actions, onSelected: onSelected),
        ],
      ],
    ),
  );
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitSheetActions<T> extends StatelessWidget {
  const UiKitSheetActions({super.key, required this.actions, required this.onSelected});

  final List<UiKitSheetAction<T>> actions;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    if (actions.isEmpty) return const SizedBox.shrink();

    final radius = BorderRadius.circular(24);
    return Material(
      color: theme.glassText.withValues(alpha: .05),
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        foregroundPainter: UiKitSurfaceRimPainter(
          corners: radius,
          color: theme.glassText.withValues(alpha: .07),
        ),
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: Column(
            children: [
              for (var index = 0; index < actions.length; index++)
                UiKitSheetActionTile(
                  action: actions[index],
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

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitSheetActionTile<T> extends StatelessWidget {
  const UiKitSheetActionTile({
    super.key,
    required this.action,
    required this.onSelected,
    this.showDivider = false,
  });

  final UiKitSheetAction<T> action;
  final ValueChanged<T> onSelected;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final iconColor = action.destructive ? theme.actionDestructive : theme.accent;
    final description = action.description;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: action.enabled ? () => onSelected(action.value) : null,
          child: Opacity(
            opacity: action.enabled ? 1 : .45,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: iconColor.withValues(alpha: .12),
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
                          style: action.destructive ? theme.destructiveTileText : theme.text.workoutExerciseTitle,
                        ),
                        if (description != null) ...[
                          const SizedBox(height: 2),
                          Text(description, style: theme.text.caption),
                        ],
                      ],
                    ),
                  ),
                  if (!action.destructive) ...[
                    const SizedBox(width: 12),
                    Assets.uikit.iconActionChevron.svg(
                      width: 18,
                      height: 18,
                      colorFilter: ColorFilter.mode(theme.textSecondary, BlendMode.srcIn),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (showDivider) Divider(height: 1, thickness: 1, color: theme.glassText.withValues(alpha: .07)),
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
