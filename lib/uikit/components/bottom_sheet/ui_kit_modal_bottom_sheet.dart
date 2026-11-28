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
  // Insets from the sheet builder's bounds to a guaranteed opaque rectangle.
  EdgeInsets? opaqueSheetInsets,
  double barrierBlurSigma = _SheetBackdropBlur.maxSigma,
}) async {
  final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
  final localizations = MaterialLocalizations.of(context);
  final occlusion = opaqueSheetInsets == null ? null : _SheetOcclusion(opaqueSheetInsets);
  final route = _BlurredBottomSheetRoute<T>(
    occlusion: occlusion,
    builder: occlusion == null ? builder : (context) => occlusion.track(builder(context)),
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
    this.occlusion,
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
  final _SheetOcclusion? occlusion;

  @override
  void dispose() {
    occlusion?.dispose();
    super.dispose();
  }

  @override
  Widget buildModalBarrier() => AnimatedBuilder(
    animation: animation!,
    child: super.buildModalBarrier(),
    builder: (context, child) {
      final sigma = offstage ? 0.0 : barrierBlurSigma * Curves.easeOut.transform(animation!.value.clamp(0.0, 1.0));
      final sheet = occlusion;
      if (sheet == null) return _SheetBackdropBlur(sigma: sigma, child: child!);
      final filter = ImageFilter.blur(sigmaX: sigma, sigmaY: sigma);
      return BackdropGroup(
        backdropKey: sheet.backdropKey,
        child: Stack(
          fit: StackFit.expand,
          children: [
            for (final edge in AxisDirection.values)
              ClipRect(
                clipper: _ExposedStrip(sheet, context, edge),
                child: BackdropFilter.grouped(enabled: sigma > 0, filter: filter, child: const SizedBox.expand()),
              ),
            child!,
          ],
        ),
      );
    },
  );
}

// The barrier paints before the sheet. Resolve the sheet's laid-out position
// during paint so dragging, rotation and resizing use the current geometry.
class _SheetOcclusion extends ChangeNotifier {
  _SheetOcclusion(this.insets);
  final EdgeInsets insets;
  final _key = GlobalKey();
  final backdropKey = BackdropKey();

  Widget track(Widget child) => NotificationListener<SizeChangedLayoutNotification>(
    onNotification: (_) {
      notifyListeners();
      return false;
    },
    child: SizeChangedLayoutNotifier(key: _key, child: child),
  );

  Rect boundsIn(BuildContext barrier) {
    final sheet = _key.currentContext?.findRenderObject() as RenderBox?;
    final target = barrier.findRenderObject();
    if (sheet == null || !sheet.hasSize || target == null) return Rect.zero;
    final core = insets.deflateRect(Offset.zero & sheet.size);
    if (core.isEmpty) return Rect.zero;
    return MatrixUtils.transformRect(sheet.getTransformTo(target), core);
  }
}

class _ExposedStrip extends CustomClipper<Rect> {
  _ExposedStrip(this.sheet, this.barrier, this.edge) : super(reclip: sheet);

  final _SheetOcclusion sheet;
  final BuildContext barrier;
  final AxisDirection edge;

  @override
  Rect getClip(Size size) {
    final screen = Offset.zero & size;
    final core = sheet.boundsIn(barrier).intersect(screen);
    if (core.isEmpty) return edge == AxisDirection.up ? screen : Rect.zero;
    return switch (edge) {
      AxisDirection.up => Rect.fromLTWH(0, 0, size.width, core.top),
      AxisDirection.down => Rect.fromLTWH(0, core.bottom, size.width, size.height - core.bottom),
      AxisDirection.left => Rect.fromLTWH(0, core.top, core.left, core.height),
      AxisDirection.right => Rect.fromLTWH(core.right, core.top, size.width - core.right, core.height),
    };
  }

  @override
  bool shouldReclip(_ExposedStrip oldClipper) => true;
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
