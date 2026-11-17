import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';

const _months = [
  'января',
  'февраля',
  'марта',
  'апреля',
  'мая',
  'июня',
  'июля',
  'августа',
  'сентября',
  'октября',
  'ноября',
  'декабря',
];
const _monthNames = [
  'Январь',
  'Февраль',
  'Март',
  'Апрель',
  'Май',
  'Июнь',
  'Июль',
  'Август',
  'Сентябрь',
  'Октябрь',
  'Ноябрь',
  'Декабрь',
];
const _weekdays = ['ПН', 'ВТ', 'СР', 'ЧТ', 'ПТ', 'СБ', 'ВС'];

DateTime? journalDate(WorkoutSummary workout) =>
    workout.startedAt?.toLocal() ?? workout.finishedAt?.toLocal() ?? workout.scheduledDate;
String journalMonth(DateTime date) => '${_monthNames[date.month - 1]} ${date.year}';
String journalWeekday(DateTime date) => _weekdays[date.weekday - 1];
String journalTime(DateTime date) =>
    '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
String journalShortDate(DateTime date) => '${date.day} ${_months[date.month - 1]}';
String journalFullDate(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year} · ${journalTime(date)}'.toUpperCase();
String journalNumber(num value) =>
    value == value.roundToDouble() ? value.toInt().toString() : value.toString().replaceAll('.', ',');
String journalCount(int count) {
  final lastTwo = count % 100;
  final last = count % 10;
  return '$count ${lastTwo >= 11 && lastTwo <= 14
      ? 'тренировок'
      : last == 1
      ? 'тренировка'
      : last >= 2 && last <= 4
      ? 'тренировки'
      : 'тренировок'}';
}

int journalSetCount(Workout workout) =>
    workout.executions.fold(0, (sum, e) => sum + e.sets.where((s) => s.outcome == WorkoutSetOutcome.performed).length);
num journalVolume(Workout workout) => workout.executions.fold<num>(
  0,
  (sum, e) =>
      sum +
      e.sets
          .where((s) => s.outcome == WorkoutSetOutcome.performed)
          .fold<num>(0, (total, s) => total + (s.weightKg ?? 0) * (s.repetitions ?? 0)),
);
