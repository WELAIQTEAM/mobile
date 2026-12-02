import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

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
String journalShortDate(DateTime date) => '${date.day} ${_months[date.month - 1]}';
String journalNumber(num value) =>
    value == value.roundToDouble() ? value.toInt().toString() : value.toString().replaceAll('.', ',');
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
