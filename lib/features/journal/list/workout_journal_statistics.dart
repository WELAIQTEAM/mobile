import 'package:fitai/gen/assets.gen.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/list/workout_journal_format.dart';
import 'package:fitai/uikit/components/shimmer/ui_kit_shimmer.dart';
import 'package:fitai/uikit/theme/ui_kit_theme.dart';
import 'package:flutter/widgets.dart';

class WorkoutJournalStatistics extends StatelessWidget {
  const WorkoutJournalStatistics({super.key, required this.workouts, required this.isAvailable, required this.isLoading});

  final List<WorkoutHistory> workouts;
  final bool isAvailable;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final duration = workouts.fold<Duration>(Duration.zero, (sum, workout) => sum + workout.duration);
    final volumes = workouts.map((workout) => workout.volumeKg).whereType<num>();
    final totalVolume = volumes.fold<num>(0, (sum, volume) => sum + volume);
    final time = [
      if (duration.inHours > 0) '${duration.inHours} ч',
      '${duration.inMinutes % 60} мин',
    ].join(' ');
    return Row(children: [
      Expanded(child: _Statistic(label: 'Тренировки', value: isAvailable ? '${workouts.length}' : '—', imageIndex: 0, isLoading: isLoading)),
      const SizedBox(width: 6),
      Expanded(child: _Statistic(label: 'Время', value: isAvailable ? time : '—', imageIndex: 1, isLoading: isLoading)),
      const SizedBox(width: 6),
      Expanded(child: _Statistic(
        label: 'Вес',
        value: isAvailable && (workouts.isEmpty || volumes.isNotEmpty) ? '${journalNumber(totalVolume)} кг' : '—',
        imageIndex: 2,
        isLoading: isLoading,
      )),
    ]);
  }
}

class _Statistic extends StatelessWidget {
  const _Statistic({required this.label, required this.value, required this.imageIndex, required this.isLoading});

  final String label;
  final String value;
  final int imageIndex;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final theme = UiKitTheme.of(context);
    final positions = [const Offset(-0.0193, 0), const Offset(-1.1703, -0.0556), const Offset(-2.1935, -0.0758)];
    final scales = [const Size(3, 1), const Size(3.3394, 1.1131), const Size(3.2321, 1.0758)];
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(color: theme.surface, borderRadius: BorderRadius.circular(12)),
      child: Row(children: [
        ClipRect(child: SizedBox(width: 28, height: 28, child: OverflowBox(
          alignment: Alignment.topLeft,
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          child: Transform.translate(offset: positions[imageIndex] * 28, child: Image.asset(
            Assets.uikit.journalStatistics.path, width: 28 * scales[imageIndex].width, height: 28 * scales[imageIndex].height, fit: BoxFit.fill,
          )),
        ))),
        const SizedBox(width: 8),
        Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: theme.text.s12Muted, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          if (isLoading)
            const SizedBox(height: 20, child: Align(
              alignment: Alignment.centerLeft,
              child: UiKitShimmer(child: UiKitShimmerBlock(width: 48, height: 12, radius: 4)),
            ))
          else
            Text(value, style: theme.text.s14.w400.primary, maxLines: 1, overflow: TextOverflow.ellipsis),
        ])),
      ]),
    );
  }
}
