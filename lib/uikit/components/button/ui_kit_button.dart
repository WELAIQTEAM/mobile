import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum UiKitButtonSize { standard }

enum UiKitButtonWidth { content, expanded }

enum UiKitButtonVariant { primary }

class UiKitButton extends StatelessWidget {
  const UiKitButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailing,
    this.size = UiKitButtonSize.standard,
    this.width = UiKitButtonWidth.expanded,
    this.variant = UiKitButtonVariant.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? trailing;
  final UiKitButtonSize size;
  final UiKitButtonWidth width;
  final UiKitButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final height = switch (size) { UiKitButtonSize.standard => 52.0 };
    final (background, textStyle) = switch (variant) {
      UiKitButtonVariant.primary => (theme.accent, theme.text.s16.w600.onAccent),
    };

    return SizedBox(
      height: height,
      width: width == UiKitButtonWidth.expanded ? double.infinity : null,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Opacity(
            opacity: onPressed == null ? 0.5 : 1,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisSize: width == UiKitButtonWidth.expanded
                    ? MainAxisSize.max
                    : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      label,
                      style: textStyle,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 4),
                    IconTheme(
                      data: IconThemeData(color: theme.textOnAccent, size: 20),
                      child: trailing!,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

@Preview(name: 'Button')
Widget uiKitButtonPreview() => SizedBox(
  width: 361,
  child: UiKitButton(
    label: 'Start workout',
    onPressed: () {},
    trailing: SvgPicture.asset('assets/uikit/play.svg'),
  ),
);
