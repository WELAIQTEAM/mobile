import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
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
          minimum: const EdgeInsets.only(bottom: 34),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const UiKitBottomSheetHandle(),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: header),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Material(
                      color: const Color(0x0DFFFFFF),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0x12FFFFFF)),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < actions.length; i++) ...[
                              if (i > 0) const Divider(height: 1, thickness: 1, color: Color(0x12FFFFFF)),
                              Opacity(
                                opacity: actions[i].enabled ? 1 : .45,
                                child: InkWell(
                                  onTap: actions[i].enabled ? () => onSelected(actions[i].value) : null,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 40,
                                          height: 40,
                                          decoration: BoxDecoration(
                                            color: (actions[i].destructive ? const Color(0xFFFF5C5E) : theme.accent)
                                                .withValues(alpha: .12),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Center(
                                            child: SvgPicture.asset(
                                              actions[i].iconAsset,
                                              width: 20,
                                              height: 20,
                                              colorFilter: ColorFilter.mode(
                                                actions[i].destructive ? const Color(0xFFFF5C5E) : theme.accent,
                                                BlendMode.srcIn,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                actions[i].label,
                                                style: theme.text.s16.w600.primary.copyWith(
                                                  fontSize: 15,
                                                  height: 1.25,
                                                  color: actions[i].destructive
                                                      ? const Color(0xFFFF5C5E)
                                                      : theme.textPrimary,
                                                ),
                                              ),
                                              if (actions[i].description != null) ...[
                                                const SizedBox(height: 2),
                                                Text(
                                                  actions[i].description!,
                                                  style: theme.text.s12.w400.secondary.copyWith(height: 1.25),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        if (!actions[i].destructive) ...[
                                          const SizedBox(width: 8),
                                          Icon(Icons.chevron_right, size: 18, color: theme.textSecondary),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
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
