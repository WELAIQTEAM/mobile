import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/components/blur/ui_kit_bounded_blur.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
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
    this.retainAppearanceWhenDisabled = false,
    this.boundedBlur = false,
    this.borderRadius,
    this.height,
    this.labelStyle,
    this.leadingSpacing = 4,
    this.glow = true,
    this.glowRadius,
    this.minimumWidth,
  });

  const UiKitButton.glowing({
    Key? key,
    required String label,
    required VoidCallback? onPressed,
    Widget? leading,
    bool loading = false,
    double height = 52,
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

  final bool boundedBlur;
  final String label;
  final VoidCallback? onPressed;
  final Widget? leading;
  final Widget? trailing;
  final UiKitButtonSize size;
  final UiKitButtonWidth width;
  final UiKitButtonVariant variant;
  final bool loading;
  final bool retainAppearanceWhenDisabled;
  final double? borderRadius;
  final double? height;
  final TextStyle? labelStyle;
  final double leadingSpacing;
  final bool glow;
  final double? glowRadius;
  final double? minimumWidth;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final buttonHeight =
        height ??
        switch (size) {
          UiKitButtonSize.standard => 52.0,
          UiKitButtonSize.compact => 44.0,
          UiKitButtonSize.small => 34.0,
          UiKitButtonSize.extraSmall => 34.0,
        };
    final disabled = onPressed == null && !loading && !retainAppearanceWhenDisabled;
    final compactLabel = size == UiKitButtonSize.small || size == UiKitButtonSize.extraSmall;
    final role = compactLabel ? theme.type.bodySmall : theme.type.h4;
    final primary = variant == UiKitButtonVariant.primary;
    final glass = variant == UiKitButtonVariant.secondary || variant == UiKitButtonVariant.glass;
    final textStyle = disabled
        ? role.disabled
        : primary
        ? role.onAccent
        : role.main;
    final radius = BorderRadius.circular(borderRadius ?? 100);
    final background = variant == UiKitButtonVariant.text
        ? theme.transparent
        : disabled
        ? theme.colors.bgControl
        : primary
        ? theme.colors.bgAccent
        : theme.transparent;

    final button = Ink(
      decoration: BoxDecoration(
        color: background,
        borderRadius: radius,
      ),
      child: InkWell(
        onTap: loading ? null : onPressed,
        borderRadius: radius,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: size == UiKitButtonSize.standard
                ? 28
                : compactLabel
                ? 14
                : 20,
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
                        compactLabel ? label : label.toUpperCase(),
                        style: disabled ? textStyle : labelStyle ?? textStyle,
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
          minWidth: minimumWidth ?? (variant == UiKitButtonVariant.primary && size == UiKitButtonSize.compact ? 96 : 0),
        ),
        child: Material(type: MaterialType.transparency, child: button),
      ),
    );
    if (glass && !disabled) {
      return UiKitGradientSurface(
        radius: borderRadius ?? 100,
        boundedBlur: boundedBlur,
        blurSigma: boundedBlur ? UiKitBoundedBlur.defaultSigma : null,
        child: content,
      );
    }
    final shadow = size == UiKitButtonSize.standard ? theme.accentGlow : theme.compactAccentGlow;
    return primary && glow && !disabled
        ? DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: [glowRadius == null ? shadow : shadow.copyWith(blurRadius: glowRadius)],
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
