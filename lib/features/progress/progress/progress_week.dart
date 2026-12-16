import 'package:fitai/features/progress/domain/model/progress_week_data.dart';

export 'package:fitai/features/progress/domain/model/progress_week_data.dart'
    show progressMonday, progressDay, MuscleTotal, ProgressDayWorkout;

const progressDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const progressMonths = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

enum ProgressMeasure {
  muscles('SETS PER MUSCLE', 'sets-per-muscle'),
  sets('SETS', 'sets'),
  volume('VOLUME', 'volume');

  const ProgressMeasure(this.title, this.slug);
  final String title, slug;
}

class ProgressWeek {
  ProgressWeek({
    required this.start,
    this.nextWorkout,
    this.chartHint,
    required this.today,
    required this.dailySets,
    required this.dailyVolume,
    this.workoutsByDay = const {},
    required this.muscles,
    required this.previousSets,
    required this.previousVolume,
    required this.workouts,
    required this.previousMonthCount,
    required this.finishedDays,
    required this.scheduledDays,
    required this.monthCounts,
    required this.monthTotal,
  });
  final DateTime start, today;
  final String? nextWorkout, chartHint;
  late final List<MuscleTotal> chartMuscles = List.unmodifiable(muscles.where((m) => m.target > 0 || m.sets > 0));
  final List<int> dailySets;
  final List<double> dailyVolume;
  final Map<int, List<ProgressDayWorkout>> workoutsByDay;
  final List<MuscleTotal> muscles;
  late final List<MuscleTotal> trained = List.unmodifiable(muscles.where((m) => m.sets > 0));
  late final List<MuscleTotal> untrained = List.unmodifiable(muscles.where((m) => m.sets == 0));
  late final List<MuscleTotal> byVolume = List.unmodifiable(
    muscles.where((m) => m.volume > 0 || m.plannedVolume > 0).toList()..sort((a, b) => b.volume.compareTo(a.volume)),
  );
  late final int atTarget = trained.where((m) => m.target > 0 && m.sets >= m.target).length;
  final int previousSets, workouts, previousMonthCount, monthTotal;
  final double previousVolume;
  final Set<DateTime> finishedDays, scheduledDays;
  final Map<int, int> monthCounts;
  int get sets => dailySets.fold(0, (v, n) => v + n);
  double get volume => dailyVolume.fold(0.0, (v, n) => v + n);
  DateTime get month => progressDay(start, 6).isAfter(today) ? today : progressDay(start, 6);
  String get range {
    final end = progressDay(start, 6);
    return '${progressMonths[start.month - 1]} ${start.day}–${end.month == start.month ? '' : '${progressMonths[end.month - 1]} '}${end.day}';
  }

  factory ProgressWeek.fromData(ProgressWeekData data) {
    final upcoming = data.upcoming;
    return ProgressWeek(
      start: data.start,
      today: data.today,
      chartHint: upcoming == null ? null : _chartHint(upcoming),
      nextWorkout: upcoming == null ? null : '${progressDays[upcoming.date.weekday - 1]} · ${upcoming.title}',
      dailySets: data.dailySets,
      dailyVolume: data.dailyVolume,
      workoutsByDay: data.workoutsByDay,
      muscles: data.muscles,
      previousSets: data.previousSets,
      previousVolume: data.previousVolume,
      workouts: data.workouts,
      previousMonthCount: data.previousMonthCount,
      monthCounts: data.monthCounts,
      monthTotal: data.monthTotal,
      finishedDays: data.finishedDays,
      scheduledDays: data.scheduledDays,
    );
  }

  static String? _chartHint(UpcomingWorkout upcoming) {
    final names = upcoming.untrainedMuscles
        .map((name) => name.trim().toLowerCase())
        .where((name) => name.isNotEmpty)
        .take(3)
        .toList();
    if (names.isEmpty) return null;
    final groups = names.length == 1 ? names.first : '${names.take(names.length - 1).join(', ')} and ${names.last}';
    final day = const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ][upcoming.date.weekday - 1];
    return '${groups[0].toUpperCase()}${groups.substring(1)} ${names.length == 1 ? 'is' : 'are'} at 0 — $day’s ${upcoming.title} covers ${names.length == 1 ? 'it' : 'them'}.';
  }
}
