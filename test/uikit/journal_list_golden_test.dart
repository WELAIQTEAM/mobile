import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/model/workout_history_exercise.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/journal/list/workout_journal_initial_params.dart';
import 'package:fitai/features/journal/list/workout_journal_navigator.dart';
import 'package:fitai/features/journal/list/workout_journal_page.dart';
import 'package:fitai/features/journal/list/workout_journal_year_sheet.dart';
import 'package:fitai/features/journal/list/workout_journal_presentation_view_state.dart';
import 'package:fitai/features/journal/list/workout_journal_view_model.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/uikit/components/navigation/ui_kit_bottom_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'journal_golden_scene.dart';
import 'local_uikit_goldens.dart';

class _Navigator extends Fake implements WorkoutJournalNavigator {
  _Navigator(this.tester);
  final WidgetTester tester;
  @override
  Future<int?> chooseYear({required List<int> years, required int selected, required bool hasHistory}) =>
      showJournalYearSheet(
        tester.element(find.byType(WorkoutJournalPage)),
        years: years,
        selected: selected,
        hasHistory: hasHistory,
      );
}

class _History extends Fake implements LoadWorkoutHistoryUseCase {}

class _ViewModel extends WorkoutJournalViewModel {
  _ViewModel(WorkoutJournalViewState state, WidgetTester tester) : super(state, _Navigator(tester), _History());
  @override
  void onInit() {}
}

List<WorkoutHistory> historyFixtures() => [
  for (final (day, name, minutes, volume, done, total, names, others) in [
    (20, 'Legs & glutes', 52, 4320, 15, 17, ['Cat-cow', 'Romanian deadlift', 'Goblet squat'], 5),
    (18, 'Upper body push', 45, 2860, 18, 18, ['Push-up', 'Dumbbell bench press', 'Shoulder press'], 4),
    (16, 'Full body power', 55, 5120, 16, 16, ['Deadlift', 'Front squat', 'Pull-up'], 5),
    (13, 'Legs & glutes', 50, 4180, 17, 17, ['Cat-cow', 'Romanian deadlift', 'Goblet squat'], 5),
  ])
    WorkoutHistory(
      id: 'w$day',
      title: name,
      startedAt: DateTime(2026, 11, day, 10),
      finishedAt: DateTime(2026, 11, day, 10, minutes),
      exercises: [
        for (var i = 0; i < names.length + others; i++)
          WorkoutHistoryExercise(
            id: '$day-$i',
            name: i < names.length ? names[i] : null,
            position: i,
            outcome: WorkoutHistoryExerciseOutcome.performed,
            muscles: const [
              ExerciseMuscle(muscleId: 1, profileKind: 'primary', displayPercentage: 60),
              ExerciseMuscle(muscleId: 2, profileKind: 'secondary', displayPercentage: 40),
            ],
            sets: [
              for (var j = i; j < total; j += names.length + others)
                WorkoutHistorySet(
                  id: '$day-$j',
                  outcome: j < done ? WorkoutSetOutcome.performed : WorkoutSetOutcome.skipped,
                  weightKg: j == 0 ? volume / 100 : null,
                  repetitions: j == 0 ? 100 : null,
                ),
            ],
          ),
      ],
    ),
];

void main() {
  const enabled = bool.fromEnvironment('UIKIT_GOLDENS');
  if (enabled) JournalGoldenBinding();
  setUpAll(() async {
    if (enabled) await loadJournalGoldenFonts();
  });
  for (final name in [
    'journal_list',
    'journal_list_selected',
    'journal_list_empty',
    'journal_list_loading',
    'journal_list_retry',
    'journal_list_first_year',
    'journal_list_years',
  ]) {
    final hasDesign = ['journal_list', 'journal_list_years', 'journal_list_first_year'].contains(name);
    for (final flat in [false, if (hasDesign) true]) {
      final scenario = flat ? '${name}_flat' : name;
      testWidgets(scenario, (tester) async {
        await cacheJournalMuscleImages(tester);
        final date = DateTime(2026, 11, name == 'journal_list_selected' ? 20 : 23);
        final hasData = !{'journal_list_empty', 'journal_list_loading', 'journal_list_retry'}.contains(name);
        final state = WorkoutJournalPresentationViewState(
          today: DateTime(2026, 11, 23),
          selectedDate: date,
          workouts: hasData
              ? [
                  ...historyFixtures(),
                  if (name == 'journal_list_years')
                    for (final year in [2025, 2024])
                      WorkoutHistory(
                        id: 'old-$year',
                        title: 'Prior session',
                        startedAt: DateTime(year, 11, 12),
                        finishedAt: DateTime(year, 11, 12, 1),
                        exercises: const [],
                      ),
                ]
              : [],
          loadStatus: name == 'journal_list_loading' ? const FutureResult.pending() : const FutureResult.success(null),
          hasError: name == 'journal_list_retry',
        );
        getIt.registerFactoryParam<WorkoutJournalViewModel, WorkoutJournalInitialParams, dynamic>(
          (_, _) => _ViewModel(state, tester),
        );
        addTearDown(getIt.reset);
        await pumpJournalFrame(
          tester,
          name == 'journal_list' ? 1945 : 852,
          Scaffold(
            extendBody: true,
            body: const WorkoutJournalPage(initialParams: WorkoutJournalInitialParams()),
            bottomNavigationBar: UiKitBottomNavigation(
              selectedIndex: 1,
              onSelected: (_) {},
              destinations: const [
                UiKitNavigationDestination(label: 'Workout', icon: UiKitNavigationIcon.workouts),
                UiKitNavigationDestination(label: 'Journal', icon: UiKitNavigationIcon.journal),
                UiKitNavigationDestination(label: 'Progress', icon: UiKitNavigationIcon.progress),
                UiKitNavigationDestination(label: 'Profile', icon: UiKitNavigationIcon.profile),
              ],
            ),
          ),
        );
        if (name == 'journal_list_loading') {
          await tester.pump(const Duration(milliseconds: 100));
        } else {
          await tester.pumpAndSettle();
        }
        if (name == 'journal_list_years' || name == 'journal_list_first_year') {
          await tester.tap(find.text('NOVEMBER 2026'));
          await tester.pumpAndSettle();
        }
        if (flat) await flattenJournalMaterials(tester);
        await expectUIKitGolden(find.byKey(journalFrame), scenario, folder: 'pages/WorkoutJournalPage');
      }, skip: !enabled || !autoUpdateGoldenFiles && !hasDesign);
    }
  }
}
