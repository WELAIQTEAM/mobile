import 'package:fitai/uikit/components/scaffold/ui_kit_bottom_actions.dart';
import 'dart:ui';
import 'package:fitai/features/workouts/workout/video/workout_backdrop_snapshot.dart';

import 'package:fitai/features/workouts/workout/video/workout_journal_panel.dart';
import 'package:fitai/uikit/components/scaffold/ui_kit_scaffold.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';

class WorkoutVideoStage extends StatelessWidget {
  const WorkoutVideoStage({
    super.key,
    required this.video,
    required this.header,
    required this.title,
    required this.mode,
    required this.dock,
    this.journalBuilder,
    this.rest,
    this.freezeBackdrop = false,
    this.preview = false,
    this.technique = false,
  });
  final bool freezeBackdrop, preview, technique;
  final Widget? rest;
  final Widget video, header, title, mode, dock;
  final Widget Function(EdgeInsets, Widget)? journalBuilder;
  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return UiKitScaffold(
      bodyBuilder: (context, insets) => Stack(
        fit: StackFit.expand,
        children: [
          WorkoutBackdropSnapshot(
            frozen: freezeBackdrop,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ImageFiltered(
                  enabled: rest != null,
                  imageFilter: ImageFilter.blur(sigmaX: 4, sigmaY: 4, tileMode: TileMode.clamp),
                  child: video,
                ),
                if (rest != null) ColoredBox(color: theme.colors.bgOverlay),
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
                            theme.colors.bgMain.withValues(alpha: .8),
                            theme.colors.bgMain.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                Positioned(
                  top: insets.top + 12,
                  left: insets.left,
                  right: insets.right,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      header,
                      if (rest == null && !technique) SizedBox(height: preview ? 32 : 16),
                      if (rest == null && !technique)
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: title),
                    ],
                  ),
                ),
                if (rest != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: insets.top + 72,
                    bottom: 0,
                    child: rest!,
                  )
                else
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: UiKitBottomActions(
                      color: preview || technique ? theme.transparent : null,
                      padding: const EdgeInsets.only(
                        left: 16,
                        right: 16,
                        top: 8,
                        bottom: WorkoutJournalPanel.dockBottomGap,
                      ),
                      child: Column(
                        children: [
                          mode,
                          const SizedBox(height: 6),
                          SizedBox(height: WorkoutJournalPanel.dockHeight(context)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (rest == null && journalBuilder != null) journalBuilder!(insets, dock),
        ],
      ),
    );
  }
}
