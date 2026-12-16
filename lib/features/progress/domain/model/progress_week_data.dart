DateTime progressMonday(DateTime date) => DateTime(date.year, date.month, date.day - date.weekday + 1);
DateTime progressDay(DateTime start, int offset) => DateTime(start.year, start.month, start.day + offset);

typedef MuscleTotal = ({String name, int sets, int target, double volume, double plannedVolume});

typedef ProgressDayWorkout = ({DateTime start, String title, int sets, double volume});

typedef UpcomingWorkout = ({DateTime date, String title, List<String> untrainedMuscles});

typedef ProgressWeekData = ({
  DateTime start,
  DateTime today,
  List<int> dailySets,
  List<double> dailyVolume,
  Map<int, List<ProgressDayWorkout>> workoutsByDay,
  List<MuscleTotal> muscles,
  int previousSets,
  double previousVolume,
  int workouts,
  int previousMonthCount,
  Set<DateTime> finishedDays,
  Set<DateTime> scheduledDays,
  Map<int, int> monthCounts,
  int monthTotal,
  UpcomingWorkout? upcoming,
});
