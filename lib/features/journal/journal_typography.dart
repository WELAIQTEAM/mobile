import 'package:fitai/uikit/theme/ui_kit_typography.dart';
import 'package:flutter/widgets.dart';

extension JournalTypography on UiKitTypography {
  TextStyle get journalFutureDay => stageTitle.copyWith(color: const Color(0x40FFFFFF));
  TextStyle journalInactiveYear(bool adjacent) =>
      completionTotal.copyWith(color: adjacent ? const Color(0x80FFFFFF) : const Color(0x38FFFFFF));
  TextStyle get journalEditHint => caption.copyWith(color: const Color(0xCCFFFFFF));

  TextStyle get shareBrandMark => glowingButtonLabel.copyWith(fontSize: 14.04);
  TextStyle get shareBrand => stageTitle.copyWith(fontSize: 15.12);
  TextStyle get shareDate => pillLabel.copyWith(fontSize: 10.8, color: const Color(0xB2FFFFFF));
  TextStyle get shareCount => completionCount.copyWith(fontSize: 34.56);
  TextStyle get shareCountLabel => shareDate.copyWith(fontSize: 9.72);
  TextStyle get shareTitle => completionTitle.copyWith(fontSize: 47.52);
  TextStyle get shareMetric => stageTitle.copyWith(fontSize: 21.6);
  TextStyle get shareMetricCaption => completionMetricCaption.copyWith(fontSize: 9.72, color: const Color(0xA6FFFFFF));
  TextStyle get shareRecord => pillLabel.copyWith(fontSize: 10.8, color: const Color(0xFF000000));
  TextStyle get shareInactiveMode => videoChipLabel.copyWith(color: const Color(0x8CFFFFFF));
  TextStyle get shareAction => videoBadge.copyWith(color: const Color(0xCCFFFFFF));
  TextStyle get shareDone => glassButtonLabel.copyWith(fontSize: 18);
}
