import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

enum WorkoutCompletionExit { save, leave }

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
Future<WorkoutCompletionExit?> showWorkoutCompletionLeaveSheet(BuildContext context) =>
    showUiKitModalBottomSheet<WorkoutCompletionExit>(
      context: context,
      barrierColor: UiKitTheme.of(context).actionSheetBarrier,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final t = UiKitTheme.of(context);
        return UiKitBottomSheet(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Text('NOT SAVED YET', textAlign: TextAlign.center, style: t.text.videoEyebrow),
              const SizedBox(height: 8),
              Text('LEAVE WITHOUT SAVING?', textAlign: TextAlign.center, style: t.text.sectionTitle),
              const SizedBox(height: 8),
              Text(
                'Your workout stays open. You can finish it when you’re ready.',
                textAlign: TextAlign.center,
                style: t.text.completionSubtitle,
              ),
              const SizedBox(height: 28),
              UiKitButton.glowing(
                label: 'Save workout',
                height: 52,
                onPressed: () => Navigator.of(context).pop(WorkoutCompletionExit.save),
              ),
              const SizedBox(height: 12),
              UiKitButton.glass(
                label: 'Back to workout',
                onPressed: () => Navigator.of(context).pop(WorkoutCompletionExit.leave),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 38,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Cancel', style: t.text.completionBody),
                ),
              ),
            ],
          ),
        );
      },
    );
