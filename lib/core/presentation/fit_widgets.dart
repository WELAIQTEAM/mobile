import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:fitai/core/presentation/fit_theme.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class FitCard extends StatelessWidget {
  const FitCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: FitColors.surfaceSoft,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: FitColors.border),
    ),
    child: child,
  );
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class FitImage extends StatelessWidget {
  const FitImage({
    super.key,
    this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final source = url;
    if (source == null || source.isEmpty) return _fallback();
    return CachedNetworkImage(
      imageUrl: source,
      width: width,
      height: height,
      fit: fit,
      placeholder: (_, _) => _fallback(),
      errorWidget: (_, _, _) => _fallback(),
    );
  }

  Widget _fallback() => Container(
    width: width,
    height: height,
    color: FitColors.surface,
    alignment: Alignment.center,
    child: const Icon(Icons.fitness_center, color: FitColors.muted),
  );
}
