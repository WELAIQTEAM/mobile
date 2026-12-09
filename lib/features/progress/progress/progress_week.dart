import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/progress/data/progress_reads.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';

DateTime progressMonday(DateTime date) => DateTime(date.year, date.month, date.day - date.weekday + 1);
DateTime progressDay(DateTime start, int offset) => DateTime(start.year, start.month, start.day + offset);
const progressDays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const progressMonths = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

enum ProgressMeasure {
  muscles('SETS PER MUSCLE', 'sets-per-muscle'),
  sets('SETS', 'sets'),
  volume('VOLUME', 'volume');

  const ProgressMeasure(this.title, this.slug);
  final String title, slug;
}

typedef MuscleTotal = ({String name, int sets, int target, double volume, double plannedVolume});

typedef ProgressDayWorkout = ({DateTime start, String title, int sets, double volume});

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

  factory ProgressWeek.fromSource(DateTime start, StatisticsSource source, List<Workout> plans) {
    final end = progressDay(start, 7), prior = progressDay(start, -7);
    final now = DateTime.now(), sunday = progressDay(start, 6);
    final month = sunday.isAfter(now) ? now : sunday;
    final previousMonth = DateTime(month.year, month.month - 1);
    final cutoff = month.year == now.year && month.month == now.month ? now.day : 31;
    final dailySets = List<int>.filled(7, 0), dailyVolume = List<double>.filled(7, 0);
    final workoutsByDay = <int, List<ProgressDayWorkout>>{};
    final counts = <int, int>{}, targets = <int, int>{}, volumes = <int, double>{}, monthCounts = <int, int>{};
    final plannedVolumes = <int, double>{};
    final finished = <DateTime>{}, scheduled = <DateTime>{}, doneIds = <String>{};
    int priorSets = 0, monthTotal = 0, previousMonthCount = 0;
    double priorVolume = 0;
    // Assign working sets to the most engaged muscle. Split load by the supplied percentages.
    int? primary(List<ExerciseMuscle> muscles) {
      ExerciseMuscle? best;
      for (final m in muscles) {
        if (m.displayPercentage > 0 && (best == null || m.displayPercentage > best.displayPercentage)) best = m;
      }
      return best?.muscleId;
    }

    for (final w in source.history) {
      final d = w.startedAt.toLocal(), day = progressDay(d, 0);
      if (day.year == previousMonth.year && day.month == previousMonth.month && day.day <= cutoff) previousMonthCount++;
      if (day.year == month.year && day.month == month.month) {
        monthCounts.update(day.day, (n) => n + 1, ifAbsent: () => 1);
        monthTotal++;
      }
      if (day.isBefore(prior) || !day.isBefore(end)) continue;
      final previous = day.isBefore(start);
      if (!previous) {
        finished.add(day);
        doneIds.add(w.id);
      }
      var workoutSets = 0;
      var workoutVolume = 0.0;
      for (final e in w.exercises) {
        final id = primary(e.muscles);
        final share = e.muscles.fold<num>(0, (n, m) => n + (m.displayPercentage > 0 ? m.displayPercentage : 0));
        for (final s in e.sets) {
          if (s.outcome != WorkoutSetOutcome.performed) continue;
          final kg = ((s.weightKg ?? 0) * (s.repetitions ?? 0)).toDouble();
          final working = s.kind == null || s.kind == WorkoutHistorySetKind.working;
          if (previous) {
            priorVolume += kg;
            if (working) priorSets++;
            continue;
          }
          workoutVolume += kg;
          if (working) {
            workoutSets++;
            if (id != null) counts.update(id, (n) => n + 1, ifAbsent: () => 1);
          }
          if (share > 0 && kg > 0) {
            for (final m in e.muscles.where((m) => m.displayPercentage > 0)) {
              final v = kg * m.displayPercentage / share;
              volumes.update(m.muscleId, (n) => n + v, ifAbsent: () => v);
            }
          }
        }
      }
      if (!previous) {
        final index = day.weekday - 1;
        dailySets[index] += workoutSets;
        dailyVolume[index] += workoutVolume;
        (workoutsByDay[index] ??= []).add((start: d, title: w.title, sets: workoutSets, volume: workoutVolume));
      }
    }
    for (final workouts in workoutsByDay.values) {
      workouts.sort((a, b) => a.start.compareTo(b.start));
    }
    Workout? upcoming;
    final today = progressDay(now, 0);
    for (final w in plans) {
      final date = w.scheduledDate;
      if (date == null || date.isBefore(start) || !date.isBefore(end)) continue;
      if (!doneIds.contains(w.id) && (w.status == 'template' || w.status == 'scheduled' || w.status == 'in_progress')) {
        scheduled.add(progressDay(date, 0));
        if (!date.isBefore(today) && (upcoming == null || date.isBefore(upcoming.scheduledDate!))) upcoming = w;
      }
      final exercises = {for (final e in w.exercises) e.id: e};
      for (final p in w.plan) {
        final shares = exercises[p.exerciseId]?.muscles ?? const <ExerciseMuscle>[];
        final id = primary(shares);
        final totalShare = shares.fold<num>(0, (sum, m) => sum + (m.displayPercentage > 0 ? m.displayPercentage : 0));
        final kg = p.sets.fold<double>(
          0,
          (sum, set) => sum + (set.targetWeightKg ?? 0) * (set.minReps ?? set.maxReps ?? 0),
        );
        if (totalShare > 0 && kg > 0) {
          for (final m in shares.where((m) => m.displayPercentage > 0)) {
            final portion = kg * m.displayPercentage / totalShare;
            plannedVolumes.update(m.muscleId, (n) => n + portion, ifAbsent: () => portion);
          }
        }
        if (id != null) targets.update(id, (n) => n + p.workingSets.length, ifAbsent: () => p.workingSets.length);
      }
    }
    final muscles = [
      for (final m in source.muscles)
        if (m.parentMuscleId == null ||
            counts.containsKey(m.id) ||
            targets.containsKey(m.id) ||
            volumes.containsKey(m.id) ||
            plannedVolumes.containsKey(m.id))
          (
            name: m.name,
            sets: counts[m.id] ?? 0,
            target: targets[m.id] ?? 0,
            volume: volumes[m.id] ?? 0.0,
            plannedVolume: plannedVolumes[m.id] ?? 0.0,
          ),
    ]..sort((a, b) => b.sets.compareTo(a.sets) != 0 ? b.sets.compareTo(a.sets) : a.name.compareTo(b.name));
    String? chartHint;
    if (upcoming != null) {
      final plannedIds = upcoming.plan.where((p) => p.workingSets.isNotEmpty).map((p) => p.exerciseId).toSet();
      final covered = upcoming.exercises.where((e) => plannedIds.contains(e.id)).map((e) => primary(e.muscles)).toSet();
      final names = source.muscles
          .where((m) => covered.contains(m.id) && (counts[m.id] ?? 0) == 0)
          .map((m) => m.name.trim().toLowerCase())
          .where((name) => name.isNotEmpty)
          .take(3)
          .toList();
      if (names.isNotEmpty) {
        final groups = names.length == 1 ? names.first : '${names.take(names.length - 1).join(', ')} and ${names.last}';
        final day = const [
          'Monday',
          'Tuesday',
          'Wednesday',
          'Thursday',
          'Friday',
          'Saturday',
          'Sunday',
        ][upcoming.scheduledDate!.weekday - 1];
        chartHint =
            '${groups[0].toUpperCase()}${groups.substring(1)} ${names.length == 1 ? 'is' : 'are'} at 0 — $day’s ${upcoming.title} covers ${names.length == 1 ? 'it' : 'them'}.';
      }
    }
    return ProgressWeek(
      start: start,
      today: today,
      chartHint: chartHint,
      nextWorkout: upcoming == null ? null : '${progressDays[upcoming.scheduledDate!.weekday - 1]} · ${upcoming.title}',
      dailySets: List.unmodifiable(dailySets),
      dailyVolume: List.unmodifiable(dailyVolume),
      workoutsByDay: Map.unmodifiable({
        for (final e in workoutsByDay.entries) e.key: List<ProgressDayWorkout>.unmodifiable(e.value),
      }),
      muscles: List.unmodifiable(muscles),
      previousSets: priorSets,
      previousVolume: priorVolume,
      workouts: doneIds.length,
      previousMonthCount: previousMonthCount,
      monthCounts: Map.unmodifiable(monthCounts),
      monthTotal: monthTotal,
      finishedDays: Set.unmodifiable(finished),
      scheduledDays: Set.unmodifiable(scheduled),
    );
  }
}
