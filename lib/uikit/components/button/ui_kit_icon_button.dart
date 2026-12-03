import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import 'package:flutter_svg/flutter_svg.dart';

class UiKitIconButton extends StatelessWidget {
  const UiKitIconButton({
    super.key,
    required this.iconAsset,
    required this.label,
    required this.onPressed,
    this.iconOffset = Offset.zero,
    this.dimension = 32,
    this.blur = true,
  });

  final String iconAsset;
  final String label;
  final VoidCallback? onPressed;
  final Offset iconOffset;
  final double dimension;
  final bool blur;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final disabled = onPressed == null;
    final borderRadius = BorderRadius.circular(100);
    final button = Semantics(
      button: true,
      label: label,
      enabled: !disabled,
      selected: false,
      child: SizedBox.square(
        dimension: dimension,
        child: Material(
          color: disabled ? theme.colors.bgControl : theme.transparent,
          borderRadius: borderRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            borderRadius: borderRadius,
            child: Center(
              child: Transform.translate(
                offset: iconOffset,
                child: SvgPicture.asset(
                  iconAsset,
                  colorFilter: ColorFilter.mode(
                    disabled ? theme.colors.textDisabled : theme.colors.textMain,
                    BlendMode.srcIn,
                  ),
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return !disabled ? UiKitGradientSurface(blur: blur, child: button) : button;
  }
}

@Preview(name: 'Icon button')
Widget uiKitIconButtonPreview() => Material(
  child: UiKitIconButton(iconAsset: Assets.uikit.iconClose.path, label: 'Закрыть', onPressed: () {}),
);
