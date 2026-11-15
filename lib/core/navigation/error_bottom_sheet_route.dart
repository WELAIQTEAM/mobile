import 'package:flutter/material.dart';

import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';

Future<void> showErrorBottomSheet(
  BuildContext context,
  DisplayableError error,
) => showUiKitModalBottomSheet<void>(
  context: context,
  useRootNavigator: true,
  showDragHandle: true,
  builder: (sheetContext) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            error.title.isEmpty ? 'Что-то пошло не так' : error.title,
            style: Theme.of(sheetContext).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Text(error.message),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () => Navigator.of(sheetContext).pop(),
            child: const Text('Понятно'),
          ),
        ],
      ),
    ),
  ),
);
