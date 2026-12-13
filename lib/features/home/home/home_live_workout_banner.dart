import 'dart:async';

import 'package:fitai/features/home/domain/model/home_live_workout.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class HomeLiveWorkoutBanner extends StatelessWidget {
  const HomeLiveWorkoutBanner({super.key, required this.session, required this.insets, required this.onResume});
  final HomeLiveWorkout session;
  final EdgeInsets insets;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.bgAccent,
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: theme.colors.textOnAccent.withValues(alpha: .65),
              offset: const Offset(0, 12),
              blurRadius: 30,
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.only(left: insets.left + 20, right: insets.right + 20, top: insets.top + 8, bottom: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          '●  IN PROGRESS · ${session.workout.title.toUpperCase()}',
                          style: theme.type.overline.onAccent,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            spacing: 8,
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              HomeLiveElapsed(start: session.workout.startedAt, style: theme.type.h2.onAccent),
                              Text('${session.done} / ${session.total} sets', style: theme.type.caption.onAccent),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: theme.colors.bgSecondary,
                      foregroundColor: theme.colors.textMain,
                      minimumSize: const Size(103, 44),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: onResume,
                    child: Text('RESUME', style: theme.type.h4.main),
                  ),
                ],
              ),
              if (session.labels.isNotEmpty) ...[
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (_, bounds) => Row(
                    spacing: (bounds.maxWidth / (2 * session.labels.length)).clamp(0.0, 4.0).toDouble(),
                    children: [
                      for (final label in session.labels)
                        Expanded(
                          child: Container(
                            height: 4,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              color: theme.colors.bgSecondary.withValues(
                                alpha: switch (label) {
                                  'Done' => 1.0,
                                  'Now' || 'Skipped' => .59,
                                  _ => .18,
                                },
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class HomeLiveElapsed extends StatefulWidget {
  const HomeLiveElapsed({super.key, required this.start, required this.style, this.prefix = ''});
  final DateTime? start;
  final TextStyle style;
  final String prefix;

  @override
  State<HomeLiveElapsed> createState() => _HomeLiveElapsedState();
}

class _HomeLiveElapsedState extends State<HomeLiveElapsed> {
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTimer();
  }

  @override
  void didUpdateWidget(HomeLiveElapsed oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.start != widget.start) _syncTimer();
  }

  void _syncTimer() {
    _timer?.cancel();
    if (TickerMode.valuesOf(context).enabled && widget.start != null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final start = widget.start;
    final seconds = start == null || DateTime.now().isBefore(start) ? 0 : DateTime.now().difference(start).inSeconds;
    return Text(
      '${widget.prefix}${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}',
      style: widget.style,
    );
  }
}
