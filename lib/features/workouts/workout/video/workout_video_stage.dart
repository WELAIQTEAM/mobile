import 'dart:ui';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/features/workouts/workout/video/workout_journal_panel.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class WorkoutVideoStage extends StatelessWidget {
  const WorkoutVideoStage({
    super.key,
    required this.video,
    required this.header,
    required this.title,
    required this.mode,
    required this.dock,
    this.overlays = const [],
    this.journalBuilder,
    this.rest,
  });
  final Widget? rest;
  final Widget video, header, title, mode, dock;
  final List<Widget> overlays;
  final Widget Function(EdgeInsets, Widget)? journalBuilder;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitScaffold(
      bodyBuilder: (context, insets) => Stack(
        fit: StackFit.expand,
        children: [
          video,
          if (rest != null) ...[
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                child: ColoredBox(color: theme.workoutHeaderSurface.withValues(alpha: .72)),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 240,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      theme.workoutHeaderSurface.withValues(alpha: 0),
                      theme.workoutHeaderSurface.withValues(alpha: .8),
                    ],
                  ),
                ),
              ),
            ),
          ],
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 260,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      theme.workoutHeaderSurface.withValues(alpha: .8),
                      theme.workoutHeaderSurface.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          ...overlays,
          Positioned(
            top: insets.top + 12,
            left: insets.left,
            right: insets.right,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                header,
                if (rest == null) const SizedBox(height: 20),
                if (rest == null) Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: title),
              ],
            ),
          ),
          if (rest != null)
            Positioned(
              left: insets.left + 16,
              right: insets.right + 16,
              top: insets.top + 72,
              bottom: insets.bottom + 16,
              child: rest!,
            )
          else
            Positioned(
              left: insets.left + 16,
              right: insets.right + 16,
              bottom: insets.bottom + 16,
              child: Column(
                children: [
                  mode,
                  const SizedBox(height: 12),
                  if (journalBuilder == null)
                    UiKitGradientSurface(child: dock)
                  else
                    SizedBox(height: WorkoutJournalPanel.dockHeight(context)),
                ],
              ),
            ),
          if (rest == null && journalBuilder != null) journalBuilder!(insets, dock),
        ],
      ),
    );
  }
}
