import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/journal/details/workout_journal_details_initial_params.dart';

import 'package:fitai/features/journal/list/workout_journal_year_sheet.dart';

class WorkoutJournalNavigator {
  const WorkoutJournalNavigator(this._navigator);
  final AppNavigator _navigator;

  Future<int?> chooseYear({required List<int> years, required int selected, required bool hasHistory}) => _navigator
      .showSheet((context) => showJournalYearSheet(context, years: years, selected: selected, hasHistory: hasHistory));

  Future<void> openDetails(String id) => _navigator.push<void>(
    WorkoutJournalDetailsRoute.path,
    extra: WorkoutJournalDetailsInitialParams(workoutId: id),
  );
}
