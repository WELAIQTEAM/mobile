import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/uikit/components/blur/ui_kit_gradient_surface.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';

String historySetLabel({num? kg, int? reps, num? distance, int? seconds}) {
  final parts = [
    if (kg != null) journalMetricNumber(kg),
    if (reps != null) '$reps',
    if (distance != null) '${journalMetricNumber(distance)} m',
    if (seconds != null) '$seconds s',
  ];
  if (parts.isEmpty) return '—';
  if (parts.length == 1 && kg != null) return '${parts.first} kg';
  if (parts.length == 1 && reps != null) return '${parts.first} reps';
  return parts.join(' × ');
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class ExerciseHistorySession extends StatelessWidget {
  const ExerciseHistorySession({super.key, required this.sets, required this.best, required this.skipped});
  final List<ProgressSet> sets;
  final ProgressBest? best;
  final int skipped;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context), first = sets.first;
    final record = sets.any((set) => set.id == best?.setId);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      journalEditorDate(DateTime.fromMillisecondsSinceEpoch(first.workoutStartedAtMs)),
                      style: t.text.completionBody,
                    ),
                    const SizedBox(height: 2),
                    Text(first.workoutTitle, style: t.text.caption),
                  ],
                ),
              ),
              if (record) _Pill(text: 'PERSONAL BEST', accent: true, badge: true),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final s in sets)
                _Pill(
                  text:
                      "${s.kind == 'warmup'
                          ? 'Warm-up · '
                          : s.kind == 'cooldown'
                          ? 'Cool-down · '
                          : ''}${historySetLabel(kg: s.weightKg, reps: s.reps, seconds: s.durationSec, distance: s.distanceM)}",
                  accent:
                      record &&
                      (s.id == best?.setId ||
                          (s.weightKg == best?.weightKg &&
                              s.reps == best?.reps &&
                              s.durationSec == best?.durationSec &&
                              s.distanceM == best?.distanceM)),
                ),
              if (skipped > 0) Text('$skipped skipped', style: t.text.caption),
            ],
          ),
        ],
      ),
    );
  }
}

@Deprecated('Legacy FitAI UI. Replace during screen migration.')
class _Pill extends StatelessWidget {
  const _Pill({required this.text, required this.accent, this.badge = false});
  final String text;
  final bool accent, badge;
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    if (badge) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: t.accent.withValues(alpha: .16),
          border: Border.all(color: t.accentBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.star, size: 12, color: t.accent),
            const SizedBox(width: 4),
            Text(text, style: t.text.programEyebrow),
          ],
        ),
      );
    }
    return UiKitGradientSurface(
      solidRimColor: accent ? t.accent.withValues(alpha: .45) : null,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        child: Text(
          text,
          style: accent ? t.text.journalOnVideo : t.text.videoChipLabel,
        ),
      ),
    );
  }
}

@Preview(name: 'Exercise session')
Widget historySessionPreview() => const Material(
  child: ExerciseHistorySession(
    sets: [
      ProgressSet(
        id: 'set',
        workoutId: 'w',
        workoutTitle: 'Legs',
        workoutStartedAtMs: 0,
        exercisePosition: 0,
        setPosition: 0,
        kind: 'working',
        weightKg: 72,
        reps: 10,
      ),
    ],
    best: null,
    skipped: 1,
  ),
);
