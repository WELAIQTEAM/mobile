import 'package:fitai/features/journal/list/workout_journal_format.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';

String progressNumber(num value) {
  final rounded = double.parse(value.toStringAsFixed(2));
  return journalNumber(rounded);
}

String progressMetric(num value, ProgressMetric metric) {
  final unit = switch (metric.unit) {
    'kg' => 'кг',
    'm' => 'м',
    's' => 'с',
    'reps' => 'повт.',
    _ => metric.unit,
  };
  return '${progressNumber(value)} $unit';
}

String progressChange(ProgressChange change, ProgressMetric metric) =>
    '${change.absolute > 0 ? '+' : ''}${progressMetric(change.absolute, metric)}';

String progressSetValues({double? weightKg, int? reps, int? durationSec, double? distanceM}) {
  final values = <String>[
    if (weightKg != null) '${progressNumber(weightKg)} кг',
    if (reps != null) '$reps повт.',
    if (durationSec != null) '$durationSec с',
    if (distanceM != null) '${progressNumber(distanceM)} м',
  ];
  return values.isEmpty ? 'Нет данных' : values.join(' × ');
}

String progressDate(int milliseconds) => journalShortDate(DateTime.fromMillisecondsSinceEpoch(milliseconds).toLocal());
