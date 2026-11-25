import 'package:fitai/features/journal/journal_typography.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
Future<int?> showJournalYearSheet(
  BuildContext context, {
  required List<int> years,
  required int selected,
  required bool hasHistory,
}) {
  var choice = selected;
  return showUiKitModalBottomSheet<int>(
    context: context,
    barrierColor: UiKitTheme.of(context).actionSheetBarrier,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final t = UiKitTheme.of(context);
        return UiKitBottomSheet(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('CHOOSE A YEAR', textAlign: TextAlign.center, style: t.text.collapsedProgramTitle),
              const SizedBox(height: 16),
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .48),
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    for (final (i, year) in years.indexed) ...[
                      if (i > 0) const SizedBox(height: 4),
                      Semantics(
                        selected: choice == year,
                        button: true,
                        child: choice == year
                            ? UiKitGradientSurface(
                                radius: 16,
                                child: InkWell(
                                  onTap: () => setState(() => choice = year),
                                  child: SizedBox(
                                    height: 52,
                                    child: Center(child: Text('$year', style: t.text.selectedJournalYear)),
                                  ),
                                ),
                              )
                            : Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: () => setState(() => choice = year),
                                  child: SizedBox(
                                    height: 52,
                                    child: Center(
                                      child: Text(
                                        '$year',
                                        style: t.text.journalInactiveYear((year - choice).abs() == 1),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ],
                ),
              ),
              if (hasHistory && years.length == 1) ...[
                const SizedBox(height: 16),
                Text('Your history starts in ${years.single}', textAlign: TextAlign.center, style: t.text.caption),
              ],
              const SizedBox(height: 16),
              UiKitButton.glowing(label: 'Done', height: 52, onPressed: () => Navigator.of(context).pop(choice)),
            ],
          ),
        );
      },
    ),
  );
}
