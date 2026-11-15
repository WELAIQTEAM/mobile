import 'dart:ui';

import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

Future<T?> showUiKitModalBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Color? backgroundColor,
  ShapeBorder? shape,
  bool isScrollControlled = false,
  bool useRootNavigator = false,
  bool? showDragHandle,
}) {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final localizations = MaterialLocalizations.of(context);
  return navigator.push<T>(
    _BlurredBottomSheetRoute<T>(
      builder: builder,
      capturedThemes: InheritedTheme.capture(from: context, to: navigator.context),
      isScrollControlled: isScrollControlled,
      barrierLabel: localizations.scrimLabel,
      barrierOnTapHint: localizations.scrimOnTapHint(localizations.bottomSheetLabel),
      modalBarrierColor: UiKitTheme.of(context).sheetBarrier,
      backgroundColor: backgroundColor,
      shape: shape,
      showDragHandle: showDragHandle,
    ),
  );
}

class _BlurredBottomSheetRoute<T> extends ModalBottomSheetRoute<T> {
  _BlurredBottomSheetRoute({
    required super.builder,
    required super.isScrollControlled,
    super.capturedThemes,
    super.barrierLabel,
    super.barrierOnTapHint,
    super.modalBarrierColor,
    super.backgroundColor,
    super.shape,
    super.showDragHandle,
  });

  @override
  Widget buildModalBarrier() => AnimatedBuilder(
    animation: animation!,
    child: super.buildModalBarrier(),
    builder: (context, child) => _SheetBackdropBlur(
      sigma: offstage ? 0 : 5 * Curves.easeOut.transform(animation!.value.clamp(0.0, 1.0)),
      child: child!,
    ),
  );
}

class _SheetBackdropBlur extends StatelessWidget {
  const _SheetBackdropBlur({required this.sigma, required this.child});

  final double sigma;
  final Widget child;

  @override
  Widget build(BuildContext context) => BackdropFilter(
    filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
    child: child,
  );
}

@Preview(name: 'Bottom sheet backdrop')
Widget uiKitBottomSheetBackdropPreview() => Stack(
  children: [
    Image.asset('assets/workout/overview_header.png', fit: BoxFit.cover),
    Positioned.fill(
      child: _SheetBackdropBlur(
        sigma: 5,
        child: ColoredBox(color: UiKitThemeData().sheetBarrier),
      ),
    ),
  ],
);
