import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
Future<bool?> showWorkoutFinishSheet(BuildContext context, int unloggedSets) => showUiKitModalBottomSheet<bool>(
  context: context,
  backgroundColor: Colors.transparent,
  barrierColor: UiKitTheme.of(context).actionSheetBarrier,
  isScrollControlled: true,
  waitForDismissal: true,
  builder: (context) {
    final text = UiKitTheme.of(context).text;
    return UiKitBottomSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Text(
            '$unloggedSets ${unloggedSets == 1 ? 'SET' : 'SETS'} NOT LOGGED',
            textAlign: TextAlign.center,
            style: text.overviewEyebrow,
          ),
          const SizedBox(height: 8),
          Text('FINISH WORKOUT?', textAlign: TextAlign.center, style: text.sectionTitle),
          const SizedBox(height: 8),
          Text(
            'Sets you didn’t log will be saved as skipped. You can still fix them on the next screen.',
            textAlign: TextAlign.center,
            style: text.completionSubtitle,
          ),
          const SizedBox(height: 28),
          UiKitButton.glowing(label: 'Finish workout', height: 52, onPressed: () => Navigator.pop(context, true)),
          const SizedBox(height: 12),
          UiKitButton.glass(label: 'Keep training', onPressed: () => Navigator.pop(context, false)),
        ],
      ),
    );
  },
);
