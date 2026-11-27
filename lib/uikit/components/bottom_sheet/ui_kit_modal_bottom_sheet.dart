import 'dart:ui';

import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class UiKitModalBottomSheetPage<T> extends Page<T> {
  const UiKitModalBottomSheetPage({super.key, required this.child});

  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    return _BlurredBottomSheetRoute<T>(
      settings: this,
      builder: (_) => child,
      isScrollControlled: true,
      enableDrag: false,
      barrierLabel: localizations.scrimLabel,
      barrierOnTapHint: localizations.scrimOnTapHint(localizations.bottomSheetLabel),
      modalBarrierColor: UiKitTheme.of(context).colors.bgOverlay,
      backgroundColor: UiKitTheme.of(context).transparent,
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
Future<T?> showUiKitModalBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Color? backgroundColor,
  Color? barrierColor,
  ShapeBorder? shape,
  bool isScrollControlled = false,
  bool useRootNavigator = false,
  bool? showDragHandle,
  bool waitForDismissal = false,
  double barrierBlurSigma = _SheetBackdropBlur.maxSigma,
}) async {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final localizations = MaterialLocalizations.of(context);
  final route = _BlurredBottomSheetRoute<T>(
    builder: builder,
    barrierBlurSigma: barrierBlurSigma,
    capturedThemes: InheritedTheme.capture(from: context, to: navigator.context),
    isScrollControlled: isScrollControlled,
    barrierLabel: localizations.scrimLabel,
    barrierOnTapHint: localizations.scrimOnTapHint(localizations.bottomSheetLabel),
    modalBarrierColor: barrierColor ?? UiKitTheme.of(context).colors.bgOverlay,
    backgroundColor: backgroundColor,
    shape: shape,
    showDragHandle: showDragHandle,
  );
  final result = await navigator.push<T>(route);
  if (waitForDismissal) await route.completed;
  return result;
}

class _BlurredBottomSheetRoute<T> extends ModalBottomSheetRoute<T> {
  _BlurredBottomSheetRoute({
    this.barrierBlurSigma = _SheetBackdropBlur.maxSigma,
    required super.builder,
    required super.isScrollControlled,
    super.capturedThemes,
    super.barrierLabel,
    super.barrierOnTapHint,
    super.modalBarrierColor,
    super.backgroundColor,
    super.shape,
    super.showDragHandle,
    super.settings,
    super.enableDrag,
  });

  final double barrierBlurSigma;

  @override
  Widget buildModalBarrier() => AnimatedBuilder(
    animation: animation!,
    child: super.buildModalBarrier(),
    builder: (context, child) => _SheetBackdropBlur(
      sigma: offstage ? 0 : barrierBlurSigma * Curves.easeOut.transform(animation!.value.clamp(0.0, 1.0)),
      child: child!,
    ),
  );
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class _SheetBackdropBlur extends StatelessWidget {
  const _SheetBackdropBlur({required this.sigma, required this.child});

  // The 8 px Figma backdrop blur matches this sigma in the host renderer.
  static const double maxSigma = 3.25;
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
    Assets.workout.overviewFigma.image(fit: BoxFit.cover),
    Positioned.fill(
      child: _SheetBackdropBlur(
        sigma: _SheetBackdropBlur.maxSigma,
        child: Builder(builder: (context) => ColoredBox(color: UiKitTheme.of(context).colors.bgOverlay)),
      ),
    ),
  ],
);
