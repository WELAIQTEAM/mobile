import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

Future<void> showErrorBottomSheet(BuildContext context, DisplayableError error) => showUiKitModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: false,
  backgroundColor: Colors.transparent,
  builder: (sheetContext) => ErrorBottomSheet(error: error, onDismiss: () => Navigator.pop(sheetContext)),
);

class ErrorBottomSheet extends StatelessWidget {
  const ErrorBottomSheet({super.key, required this.error, required this.onDismiss});

  final DisplayableError error;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitBottomSheet(
      confirmation: true,
      boundedBlur: true,
      blurSigma: theme.colors.bgSecondary.a == 1 ? 0 : null,
      handleSpacing: 12,
      bottomPadding: 41,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            (error.title.isEmpty ? 'Что-то пошло не так' : error.title).toUpperCase(),
            textAlign: TextAlign.center,
            style: theme.type.h2.main,
          ),
          const SizedBox(height: 12),
          Text(error.message, textAlign: TextAlign.center, style: theme.type.bodySmall.secondary),
          const SizedBox(height: 44),
          UiKitButton(label: 'OK', onPressed: onDismiss),
        ],
      ),
    );
  }
}

@Preview(name: 'Default error sheet')
Widget errorBottomSheetPreview() => ErrorBottomSheet(
  error: const DisplayableError(message: 'Не удалось загрузить тренировку.'),
  onDismiss: () {},
);
