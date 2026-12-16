import 'package:fitai/features/progress/domain/model/muscle_volume.dart';
import 'package:fitai/features/progress/domain/model/progress_statistics_data.dart';
import 'package:fitai/features/progress/domain/model/progress_week_data.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';

class CalculateProgressWeekUseCase {
  const CalculateProgressWeekUseCase();

  ProgressWeekData execute(DateTime start, StatisticsSource source, List<Workout> plans, {required DateTime now}) {
    final end = progressDay(start, 7), prior = progressDay(start, -7);
    final sunday = progressDay(start, 6);
    final month = sunday.isAfter(now) ? now : sunday;
    final previousMonth = DateTime(month.year, month.month - 1);
    final cutoff = month.year == now.year && month.month == now.month ? now.day : 31;
    final dailySets = List<int>.filled(7, 0), dailyVolume = List<double>.filled(7, 0);
    final workoutsByDay = <int, List<ProgressDayWorkout>>{};
    final actual = _WeeklyMuscles(), targets = _WeeklyMuscles();
    final monthCounts = <int, int>{};
    final finished = <DateTime>{}, scheduled = <DateTime>{}, doneIds = <String>{};
    int priorSets = 0, monthTotal = 0, previousMonthCount = 0;
    double priorVolume = 0;
    for (final w in source.history) {
      final d = w.startedAt.toLocal(), day = progressDay(d, 0);
      if (day.year == previousMonth.year && day.month == previousMonth.month && day.day <= cutoff) previousMonthCount++;
      if (day.year == month.year && day.month == month.month) {
        monthCounts.update(day.day, (n) => n + 1, ifAbsent: () => 1);
        monthTotal++;
      }
      if (day.isBefore(prior) || !day.isBefore(end)) continue;
      final previous = day.isBefore(start);
      var workoutSets = 0;
      var workoutVolume = 0.0;
      for (final exercise in w.exercises) {
        final totals = performedTotals(exercise);
        if (!previous) actual.add(exercise.muscles, totals.working, totals.kg);
        workoutSets += totals.working;
        workoutVolume += totals.kg;
      }
      if (previous) {
        priorSets += workoutSets;
        priorVolume += workoutVolume;
        continue;
      }
      finished.add(day);
      doneIds.add(w.id);
      final index = day.weekday - 1;
      dailySets[index] += workoutSets;
      dailyVolume[index] += workoutVolume;
      (workoutsByDay[index] ??= []).add((start: d, title: w.title, sets: workoutSets, volume: workoutVolume));
    }
    for (final workouts in workoutsByDay.values) {
      workouts.sort((a, b) => a.start.compareTo(b.start));
    }
    Workout? upcoming;
    final today = progressDay(now, 0);
    for (final w in plans) {
      final date = w.scheduledDate;
      if (date == null || date.isBefore(start) || !date.isBefore(end)) continue;
      if (!doneIds.contains(w.id) && (w.status == 'template' || w.status == 'in_progress')) {
        scheduled.add(progressDay(date, 0));
        if (!date.isBefore(today) && (upcoming == null || date.isBefore(upcoming.scheduledDate!))) upcoming = w;
      }
      final exercises = {for (final e in w.exercises) e.id: e};
      for (final p in w.plan) {
        final shares = exercises[p.exerciseId]?.muscles ?? const <ExerciseMuscle>[];
        final kg = p.sets.fold<double>(
          0,
          (sum, set) => sum + (set.targetWeightKg ?? 0) * (set.reps ?? 0),
        );
        targets.add(shares, p.workingSets.length, kg, includeEmpty: true);
      }
    }
    final muscles = [
      for (final m in source.muscles)
        if (m.parentMuscleId == null || actual.contains(m.id) || targets.contains(m.id))
          (
            name: m.name,
            sets: actual.sets[m.id] ?? 0,
            target: targets.sets[m.id] ?? 0,
            volume: actual.volume[m.id] ?? 0.0,
            plannedVolume: targets.volume[m.id] ?? 0.0,
          ),
    ]..sort((a, b) => b.sets.compareTo(a.sets) != 0 ? b.sets.compareTo(a.sets) : a.name.compareTo(b.name));
    return (
      start: start,
      today: today,
      upcoming: upcoming == null ? null : _upcoming(upcoming, source, actual.sets),
      dailySets: List<int>.unmodifiable(dailySets),
      dailyVolume: List<double>.unmodifiable(dailyVolume),
      workoutsByDay: Map<int, List<ProgressDayWorkout>>.unmodifiable({
        for (final e in workoutsByDay.entries) e.key: List<ProgressDayWorkout>.unmodifiable(e.value),
      }),
      muscles: List<MuscleTotal>.unmodifiable(muscles),
      previousSets: priorSets,
      previousVolume: priorVolume,
      workouts: doneIds.length,
      previousMonthCount: previousMonthCount,
      monthCounts: Map<int, int>.unmodifiable(monthCounts),
      monthTotal: monthTotal,
      finishedDays: Set<DateTime>.unmodifiable(finished),
      scheduledDays: Set<DateTime>.unmodifiable(scheduled),
    );
  }

  UpcomingWorkout _upcoming(Workout workout, StatisticsSource source, Map<int, int> counts) {
    final plannedIds = workout.plan.where((p) => p.workingSets.isNotEmpty).map((p) => p.exerciseId).toSet();
    final covered = workout.exercises
        .where((e) => plannedIds.contains(e.id))
        .map((e) => MuscleVolume.primary(e.muscles))
        .toSet();
    return (
      date: workout.scheduledDate!,
      title: workout.title,
      untrainedMuscles: List<String>.unmodifiable([
        for (final muscle in source.muscles)
          if (covered.contains(muscle.id) && (counts[muscle.id] ?? 0) == 0) muscle.name,
      ]),
    );
  }
}

class _WeeklyMuscles {
  final sets = <int, int>{};
  final volume = MuscleVolume();

  bool contains(int id) => sets.containsKey(id) || volume[id] != null;

  void add(List<ExerciseMuscle> muscles, int workingSets, double kg, {bool includeEmpty = false}) {
    volume.add(muscles, kg);
    if (!includeEmpty && workingSets == 0) return;
    final id = MuscleVolume.primary(muscles);
    if (id != null) sets[id] = (sets[id] ?? 0) + workingSets;
  }
}
