import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
enum UiKitIconButtonVariant { circle, accentCircle, plain, square }

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitIconButton extends StatelessWidget {
  const UiKitIconButton({
    super.key,
    required this.iconAsset,
    required this.label,
    required this.onPressed,
    required this.variant,
    this.isSelected = false,
    this.loading = false,
    this.iconOffset = Offset.zero,
  });

  final String iconAsset;
  final String label;
  final VoidCallback? onPressed;
  final UiKitIconButtonVariant variant;
  final bool isSelected;
  final bool loading;
  final Offset iconOffset;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final (size, radius, background, iconColor) = switch (variant) {
      UiKitIconButtonVariant.circle => (
        32.0,
        100.0,
        theme.transparent,
        theme.colors.textMain,
      ),
      UiKitIconButtonVariant.accentCircle => (
        32.0,
        100.0,
        theme.colors.bgAccent,
        theme.colors.textOnAccent,
      ),
      UiKitIconButtonVariant.plain => (
        24.0,
        12.0,
        theme.transparent,
        theme.colors.textAccent,
      ),
      UiKitIconButtonVariant.square => (
        36.0,
        12.0,
        theme.colors.bgControl,
        theme.colors.textSecondary,
      ),
    };
    final disabled = onPressed == null && !loading && !isSelected;
    final color = disabled
        ? theme.colors.bgControl
        : isSelected
        ? theme.colors.bgAccent
        : background;
    final foreground = disabled
        ? theme.colors.textDisabled
        : isSelected
        ? theme.colors.textOnAccent
        : iconColor;
    final borderRadius = BorderRadius.circular(radius);
    final button = Semantics(
      button: true,
      label: label,
      enabled: onPressed != null && !loading,
      selected: isSelected,
      child: SizedBox.square(
        dimension: size,
        child: Material(
          color: color,
          borderRadius: borderRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: loading ? null : onPressed,
            borderRadius: borderRadius,
            child: Center(
              child: loading
                  ? CupertinoActivityIndicator(radius: 10, color: foreground)
                  : Transform.translate(
                      offset: iconOffset,
                      child: SvgPicture.asset(
                        iconAsset,
                        colorFilter: ColorFilter.mode(foreground, BlendMode.srcIn),
                        excludeFromSemantics: true,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
    return variant == UiKitIconButtonVariant.circle && !disabled && !isSelected
        ? UiKitGradientSurface(child: button)
        : button;
  }
}

@Preview(name: 'Icon buttons')
Widget uiKitIconButtonPreview() => Material(
  child: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      UiKitIconButton(
        iconAsset: Assets.uikit.iconClose.path,
        label: 'Закрыть',
        onPressed: () {},
        variant: UiKitIconButtonVariant.circle,
      ),
      UiKitIconButton(
        iconAsset: Assets.uikit.iconMore.path,
        label: 'Действия с упражнением',
        onPressed: () {},
        variant: UiKitIconButtonVariant.accentCircle,
      ),
      UiKitIconButton(
        iconAsset: Assets.uikit.iconMore.path,
        label: 'Ещё',
        onPressed: () {},
        variant: UiKitIconButtonVariant.plain,
      ),
      UiKitIconButton(
        iconAsset: Assets.uikit.iconCheck.path,
        label: 'Записать',
        onPressed: () {},
        variant: UiKitIconButtonVariant.square,
      ),
      UiKitIconButton(
        iconAsset: Assets.uikit.iconCheck.path,
        label: 'Записано',
        onPressed: null,
        variant: UiKitIconButtonVariant.square,
        isSelected: true,
      ),
      UiKitIconButton(
        iconAsset: Assets.uikit.iconCheck.path,
        label: 'Недоступно',
        onPressed: null,
        variant: UiKitIconButtonVariant.square,
      ),
      UiKitIconButton(
        iconAsset: Assets.uikit.iconCheck.path,
        label: 'Загрузка',
        onPressed: null,
        variant: UiKitIconButtonVariant.square,
        loading: true,
      ),
    ],
  ),
);
