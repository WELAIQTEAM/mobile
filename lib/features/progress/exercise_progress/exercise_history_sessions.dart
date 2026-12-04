import 'package:fitai/features/journal/details/journal_summary_format.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/uikit/components/chip/ui_kit_chip.dart';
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
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 12),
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
                      style: t.type.body.main,
                    ),
                    const SizedBox(height: 4),
                    Text(first.workoutTitle, style: t.type.caption.secondary),
                  ],
                ),
              ),
              if (record) const _PersonalBestBadge(),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final s in sets)
                UiKitChip(
                  blur: false,
                  label:
                      "${s.kind == 'warmup'
                          ? 'Warm-up · '
                          : s.kind == 'cooldown'
                          ? 'Cool-down · '
                          : ''}${historySetLabel(kg: s.weightKg, reps: s.reps, seconds: s.durationSec, distance: s.distanceM)}",
                ),
              if (skipped > 0) Text('$skipped skipped', style: t.type.caption.secondary),
            ],
          ),
        ],
      ),
    );
  }
}

class _PersonalBestBadge extends StatelessWidget {
  const _PersonalBestBadge();
  @override
  Widget build(BuildContext context) {
    final t = UiKitTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        color: t.colors.bgAccentSubtle,
        border: Border.all(color: t.colors.borderAccent),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star, size: 12, color: t.colors.textAccent),
          const SizedBox(width: 4),
          Text('PERSONAL BEST', style: t.type.overline.accent),
        ],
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
