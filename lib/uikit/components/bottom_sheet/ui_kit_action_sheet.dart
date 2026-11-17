import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';

class UiKitSheetAction<T> {
  const UiKitSheetAction({required this.value, required this.label, required this.iconAsset, this.destructive = false, this.enabled = true});

  final T value;
  final String label;
  final String iconAsset;
  final bool destructive;
  final bool enabled;
}

Future<T?> showUiKitActionSheet<T>({
  required BuildContext context,
  required Widget header,
  required List<UiKitSheetAction<T>> actions,
}) => showUiKitModalBottomSheet<T>(
  context: context,
  backgroundColor: Colors.transparent,
  isScrollControlled: true,
  waitForDismissal: true,
  builder: (context) => UiKitActionSheet<T>(
    header: header,
    actions: actions,
    onSelected: (value) => Navigator.of(context).pop(value),
  ),
);

class UiKitActionSheet<T> extends StatelessWidget {
  const UiKitActionSheet({super.key, required this.header, required this.actions, required this.onSelected});

  final Widget header;
  final List<UiKitSheetAction<T>> actions;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: UiKitBottomSheetSurface(
        color: theme.menuSheetSurface,
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const UiKitBottomSheetHandle(),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: header),
              const SizedBox(height: 24),
              Material(
                type: MaterialType.transparency,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Divider(height: 0.4, thickness: 0.4, color: theme.overlayBright),
                        ),
                      Opacity(
                        opacity: actions[i].enabled ? 1 : 0.45,
                        child: InkWell(
                          onTap: actions[i].enabled ? () => onSelected(actions[i].value) : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            child: SizedBox(
                              height: 40,
                              child: Row(
                                children: [
                                  SizedBox.square(
                                    dimension: 24,
                                    child: Center(child: SvgPicture.asset(actions[i].iconAsset)),
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(child: Text(actions[i].label, style: actions[i].destructive
                                      ? theme.destructiveActionText : theme.text.s16.w400.primary)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Action bottom sheet')
Widget uiKitActionSheetPreview() => UiKitActionSheet<int>(
  header: const Text('Упражнение'),
  actions: [UiKitSheetAction(value: 1, label: 'Изменить порядок', iconAsset: Assets.uikit.iconReorder.path)],
  onSelected: (_) {},
);
