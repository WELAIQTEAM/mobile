import 'package:fitai/uikit/components/bottom_sheet/ui_kit_bottom_sheet_surface.dart';
import 'package:fitai/uikit/components/bottom_sheet/ui_kit_modal_bottom_sheet.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

enum ProfileConfirmation { logout, delete }

Future<bool?> showProfileConfirmation(BuildContext context, ProfileConfirmation action) =>
    showUiKitModalBottomSheet<bool>(
      context: context,
      opaqueSheetInsets: action == ProfileConfirmation.delete && UiKitTheme.of(context).colors.bgSecondary.a == 1
          ? UiKitBottomSheet.confirmationOpaqueInsets
          : null,
      isScrollControlled: true,
      waitForDismissal: true,
      backgroundColor: UiKitTheme.of(context).transparent,
      builder: (context) =>
          ProfileConfirmationSheet(action: action, onClose: (result) => Navigator.of(context).pop(result)),
    );

class ProfileConfirmationSheet extends StatelessWidget {
  const ProfileConfirmationSheet({super.key, required this.action, required this.onClose});
  final ProfileConfirmation action;
  final ValueChanged<bool> onClose;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context), logout = action == ProfileConfirmation.logout;
    return UiKitBottomSheet(
      confirmation: true,
      boundedBlur: !logout,
      blurSigma: !logout && t.colors.bgSecondary.a == 1 ? 0 : null,
      handleSpacing: 12,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              logout ? 'ACCOUNT' : 'CAN’T BE UNDONE',
              textAlign: TextAlign.center,
              style: logout ? t.type.overline.accent : t.type.overline.error,
            ),
            const SizedBox(height: 12),
            Text(logout ? 'LOG OUT?' : 'DELETE ACCOUNT?', textAlign: TextAlign.center, style: t.type.h2.main),
            const SizedBox(height: 12),
            Text(
              logout
                  ? 'Your workouts are saved to your account. Log back in any time.'
                  : 'All workouts, progress and PRs will be permanently deleted. Your subscription is managed in the App Store.',
              textAlign: TextAlign.center,
              style: t.type.bodySmall.secondary,
            ),
            SizedBox(height: logout ? 44 : 36),
            if (logout) ...[
              UiKitButton(label: 'Stay logged in', onPressed: () => onClose(false)),
              const SizedBox(height: 12),
            ],
            Material(
              color: t.colors.bgError,
              shape: StadiumBorder(side: BorderSide(color: t.colors.borderError)),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: logout ? () => onClose(true) : null,
                child: SizedBox(
                  height: 52,
                  child: Center(child: Text(logout ? 'LOG OUT' : 'DELETE ACCOUNT', style: t.type.h4.error)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
