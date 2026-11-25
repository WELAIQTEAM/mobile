import 'package:fitai/gen/assets.gen.dart';
import 'dart:ui';

import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
enum UiKitButtonSize { standard, compact, small, extraSmall }

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
enum UiKitButtonWidth { content, expanded }

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
enum UiKitButtonVariant { primary, secondary, text, glass }

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitButton extends StatelessWidget {
  const UiKitButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leading,
    this.trailing,
    this.size = UiKitButtonSize.standard,
    this.width = UiKitButtonWidth.expanded,
    this.variant = UiKitButtonVariant.primary,
    this.loading = false,
    this.borderRadius,
    this.height,
    this.labelStyle,
    this.leadingSpacing = 4,
    this.glow = false,
  });

  const UiKitButton.glowing({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    Widget? leading,
    bool loading = false,
    double height = 56,
  }) : this(
         key: key,
         label: label,
         onPressed: onPressed,
         leading: leading,
         leadingSpacing: 8,
         loading: loading,
         height: height,
         borderRadius: 100,
         glow: true,
       );

  const UiKitButton.glass({Key? key, required String label, required VoidCallback? onPressed, Widget? leading})
    : this(
        key: key,
        label: label,
        onPressed: onPressed,
        leading: leading,
        leadingSpacing: 8,
        height: 52,
        borderRadius: 100,
        variant: UiKitButtonVariant.glass,
      );

  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final Widget? trailing;
  final UiKitButtonSize size;
  final UiKitButtonWidth width;
  final UiKitButtonVariant variant;
  final bool loading;
  final double? borderRadius;
  final double? height;
  final TextStyle? labelStyle;
  final double leadingSpacing;
  final bool glow;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final buttonHeight =
        height ??
        switch (size) {
          UiKitButtonSize.standard => 48.0,
          UiKitButtonSize.compact => 36.0,
          UiKitButtonSize.small => 32.0,
          UiKitButtonSize.extraSmall => 28.0,
        };
    final (background, textStyle) = switch (variant) {
      UiKitButtonVariant.primary => (
        Colors.transparent,
        size == UiKitButtonSize.standard ? theme.text.s14Line24.w600.onGradient : theme.text.s14.w600.onGradient,
      ),
      UiKitButtonVariant.secondary => (theme.surfaceSelected, theme.text.s12.w400.accent),
      UiKitButtonVariant.text => (Colors.transparent, theme.text.s14.w400.accent),
      UiKitButtonVariant.glass => (Colors.transparent, theme.text.glassButtonLabel),
    };
    final radius = BorderRadius.circular(
      borderRadius ??
          (variant == UiKitButtonVariant.secondary
              ? 100
              : size == UiKitButtonSize.standard
              ? 20
              : 12),
    );

    final button = Ink(
      decoration: BoxDecoration(
        color: variant == UiKitButtonVariant.primary ? null : background,
        gradient: variant == UiKitButtonVariant.primary
            ? (size == UiKitButtonSize.compact ? theme.compactPrimaryGradient : theme.primaryGradient)
            : null,
        borderRadius: radius,
      ),
      child: InkWell(
        onTap: loading ? null : onPressed,
        borderRadius: radius,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: switch (variant) {
              UiKitButtonVariant.primary => 16,
              UiKitButtonVariant.secondary => 10,
              UiKitButtonVariant.text => 0,
              UiKitButtonVariant.glass => 16,
            },
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: loading ? 0 : 1,
                child: Row(
                  mainAxisSize: width == UiKitButtonWidth.expanded ? MainAxisSize.max : MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (leading != null) ...[
                      IconTheme(
                        data: IconThemeData(color: textStyle.color, size: 16),
                        child: leading!,
                      ),
                      SizedBox(width: leadingSpacing),
                    ],
                    Flexible(
                      child: Text(
                        glow || variant == UiKitButtonVariant.glass ? label.toUpperCase() : label,
                        style: labelStyle ?? (glow ? theme.text.glowingButtonLabel : textStyle),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (trailing != null) ...[
                      const SizedBox(width: 4),
                      IconTheme(
                        data: IconThemeData(color: textStyle.color, size: 20),
                        child: trailing!,
                      ),
                    ],
                  ],
                ),
              ),
              if (loading)
                Positioned.fill(
                  child: Center(
                    child: CupertinoActivityIndicator(radius: 10, color: textStyle.color),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    final content = SizedBox(
      height: buttonHeight,
      width: width == UiKitButtonWidth.expanded ? double.infinity : null,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: variant == UiKitButtonVariant.primary && size == UiKitButtonSize.compact ? 96 : 0,
        ),
        child: Opacity(
          opacity: onPressed == null && !loading ? 0.5 : 1,
          child: Material(
            color: Colors.transparent,
            child: variant == UiKitButtonVariant.secondary
                ? ClipRRect(
                    borderRadius: radius,
                    child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2), child: button),
                  )
                : button,
          ),
        ),
      ),
    );
    if (variant == UiKitButtonVariant.glass) {
      return UiKitGradientSurface(child: content);
    }
    return glow && onPressed != null
        ? DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: [BoxShadow(color: theme.accent.withValues(alpha: .45), blurRadius: 17)],
            ),
            child: content,
          )
        : content;
  }
}

@Preview(name: 'Button')
Widget uiKitButtonPreview() => SizedBox(
  width: 361,
  child: UiKitButton(
    label: 'Start workout',
    onPressed: () {},
    trailing: SvgPicture.asset(Assets.uikit.play.path),
  ),
);

@Preview(name: 'Disabled primary button')
Widget uiKitDisabledButtonPreview() => const SizedBox(
  width: 337,
  child: UiKitButton(label: 'Заменить упражнение', onPressed: null),
);

@Preview(name: 'Glowing button')
Widget uiKitGlowingButtonPreview() => SizedBox(
  width: 361,
  child: UiKitButton.glowing(label: 'Save changes', onPressed: () {}),
);

@Preview(name: 'Glass button')
Widget uiKitGlassButtonPreview() => SizedBox(
  width: 361,
  child: UiKitButton.glass(
    label: 'Add exercise',
    leading: Assets.uikit.iconActivePlus.svg(width: 16, height: 16),
    onPressed: () {},
  ),
);

@Preview(name: 'Compact secondary button')
Widget uiKitCompactButtonPreview() => UiKitButton(
  label: 'Все упражнения',
  onPressed: () {},
  size: UiKitButtonSize.small,
  width: UiKitButtonWidth.content,
  variant: UiKitButtonVariant.secondary,
);

@Preview(name: 'Compact primary button')
Widget uiKitCompactPrimaryButtonPreview() => UiKitButton(
  label: 'Finish',
  onPressed: () {},
  size: UiKitButtonSize.compact,
  width: UiKitButtonWidth.content,
);

@Preview(name: 'Loading button')
Widget uiKitLoadingButtonPreview() => const UiKitButton(
  label: 'Start workout',
  onPressed: null,
  loading: true,
);
