import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/app_bar/ui_kit_app_bar.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class CoachStepLayout extends StatelessWidget {
  const CoachStepLayout({
    super.key,
    required this.onBack,
    required this.step,
    required this.title,
    this.description,
    required this.content,
    required this.action,
    required this.onAction,
    this.onSecondaryAction,
    this.secondaryAction,
  });

  final VoidCallback onBack, onAction;
  final VoidCallback? onSecondaryAction;
  final String step, title, action;
  final String? description, secondaryAction;
  final List<Widget> content;

  @override
  Widget build(BuildContext context) {
    final type = UiKitTheme.of(context).type;
    return UiKitScaffold(
      appBar: UiKitAppBar(
        onBack: onBack,
        toolbarHeight: 68,
        leadingWidth: 76,
        backButton: UiKitIconButton(
          iconAsset: Assets.uikit.iconActiveBack.path,
          dimension: 44,
          blur: false,
          label: 'Back',
          onPressed: onBack,
        ),
      ),
      bodyBuilder: (context, insets) => Padding(
        padding: EdgeInsets.only(
          top: insets.top,
          left: insets.left + 16,
          right: insets.right + 16,
          bottom: insets.bottom + 16,
        ),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  Text(step.toUpperCase(), style: type.overline.accent),
                  const SizedBox(height: 4),
                  Text(title.toUpperCase(), style: type.h1.main),
                  if (description != null) ...[
                    const SizedBox(height: 4),
                    Text(description!, style: type.body.secondary),
                  ],
                  for (final section in content) ...[const SizedBox(height: 24), section],
                  const SizedBox(height: 16),
                ],
              ),
            ),
            ClipRect(
              child: Column(
                children: [
                  UiKitButton(label: action, onPressed: onAction),
                  if (secondaryAction != null) ...[
                    const SizedBox(height: 8),
                    UiKitButton(
                      label: secondaryAction!,
                      variant: UiKitButtonVariant.text,
                      onPressed: onSecondaryAction,
                    ),
                  ],
                ],
              ),
            ),
            if (secondaryAction == null) const SizedBox(height: 60),
          ],
        ),
      ),
    );
  }
}

class CoachStepBadge extends StatelessWidget {
  const CoachStepBadge(this.number, {super.key});
  final int number;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: theme.colors.bgAccent, shape: BoxShape.circle),
      child: Text('$number', style: theme.type.caption.onAccent),
    );
  }
}

class CoachPanel extends StatelessWidget {
  const CoachPanel({super.key, required this.child, this.ink = false});
  final bool ink;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final colors = UiKitTheme.of(context).colors;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(color: colors.borderMain),
    );
    final content = Padding(padding: const EdgeInsets.all(1), child: child);
    if (ink) {
      return Material(color: colors.bgSecondary, shape: shape, clipBehavior: Clip.antiAlias, child: content);
    }
    return DecoratedBox(
      decoration: ShapeDecoration(color: colors.bgSecondary, shape: shape),
      child: content,
    );
  }
}
