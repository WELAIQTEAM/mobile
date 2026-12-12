import 'package:fitai/features/workouts/workout/list/workout_leave_sheet.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_progress.dart';
import 'package:fitai/uikit/components/exercise/ui_kit_active_exercise_card.dart';
import 'package:fitai/uikit/components/exercise/exercise_note_sheet.dart';
import 'package:fitai/features/workouts/workout/workout_finish_sheet.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_sheet.dart';
import 'package:fitai/features/workouts/workout/video/journal_exercise_history.dart';
import 'package:fitai/features/journal/domain/model/workout_history_set.dart';
import 'package:fitai/features/workouts/workout/video/workout_settings_sheet.dart';
import 'package:fitai/uikit/components/progress/ui_kit_workout_progress.dart';
import 'package:fitai/features/workouts/domain/model/exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_overview_content.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/exercise_sets/exercise_sets_view_model.dart';
import 'package:fitai/features/workouts/workout/list/workout_list_view.dart';
import 'package:fitai/features/workouts/workout/workout_initial_params.dart';
import 'package:fitai/features/workouts/workout/workout_presentation_view_state.dart';
import 'package:fitai/features/workouts/workout/workout_view_model.dart';

import 'dart:ui' as ui;
import 'package:fitai/features/workouts/domain/model/workout_progress.dart';
import 'package:fitai/features/workouts/workout/video/workout_rest_next.dart';
import 'package:fitai/features/workouts/workout/video/workout_video_view.dart';
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cached_network_image/cached_network_image.dart';

JournalHistory _journalHistory({bool throughNovember13 = false}) => (
  sessions: [
    for (var i = 0; i < 5; i++)
      ExerciseSession(
        '$i',
        DateTime(2026, 11, (throughNovember13 ? 13 : 20) - i * 7),
        [
          'Legs & glutes · Week 3',
          'Legs & glutes · Week 2',
          'Legs & glutes · Week 1',
          'Legs & glutes · Intro',
          'First session',
        ][i],
        [
          for (var j = 0; j < 3; j++)
            WorkoutHistorySet(
              id: '$i-$j',
              outcome: !throughNovember13 && i == 0 && j == 2 ? WorkoutSetOutcome.skipped : WorkoutSetOutcome.performed,
              weightKg: (throughNovember13 ? [68, 66, 64, 60, 60] : [72, 68, 66, 64, 60])[i],
              repetitions: i == 3 && j == 2 ? 8 : 10,
            ),
        ],
      ),
  ],
  bestWorkoutId: '0',
);

class _WorkoutActions extends Fake implements WorkoutViewModel {
  _WorkoutActions(this.state, [this.context]);
  final BuildContext? context;
  @override
  Future<void> returnToWorkoutDetails() async {
    await showWorkoutLeaveSheet(context!, state.elapsedLabel(), const Stream.empty());
  }

  @override
  Future<void> finishFromMenu() async {
    final progress = state.progressForList(state.listSetOutcomes);
    await showWorkoutFinishSheet(context!, progress.total - progress.done - progress.skipped);
  }

  @override
  Future<void> editJournalExerciseNote(int index, String? label) async {
    final item = state.exercises[index];
    await editJournalNote(
      context!,
      initial: '',
      label: label ?? item.exercise.name,
      image: CachedNetworkImageProvider(item.exercise.imageUrl!),
    );
  }

  @override
  Future<void> showExerciseActions(int index, {String? label}) async {
    final item = state.exercises[index];
    await showJournalExerciseSheet(
      context!,
      item,
      label,
      history: state.exerciseHistory[item.exercise.id],
      hasNote: false,
    );
  }

  @override
  Future<void> showJournalExerciseActions(int index, String? label) async {
    await showJournalExerciseSheet(
      context!,
      state.exercises[index],
      label,
      hasNote: false,
    );
  }

  @override
  Future<void> showWorkoutSettings() async {
    await showWorkoutSettingsSheet(
      context!,
      restSeconds: state.exercises[state.exerciseIndex].planned.restSeconds,
      soundEnabled: state.soundEnabled,
      onSoundChanged: (_) {},
    );
  }

  @override
  final WorkoutViewState state;
  @override
  WorkoutResumeProgress get nextAfterRest =>
      WorkoutResumeProgress(exerciseIndex: 1, setIndex: state.setNumber, weightKg: 72, repetitions: 10);
  @override
  WorkoutRestNext? get restNext => WorkoutRestNext.from(state, nextAfterRest);
  @override
  Future<void> selectExercise(int index) async {}
  @override
  Stream<WorkoutViewState> get stream => const Stream.empty();
}

class _ExerciseLog extends Fake implements ExerciseSetsViewModel {
  _ExerciseLog(this.state);
  @override
  final ExerciseSetsViewState state;
  @override
  Stream<ExerciseSetsViewState> get stream => const Stream.empty();
}

enum WorkoutSceneMode {
  listStart,
  listComplete,
  listLeave,
  listRest,
  listHistory,
  list,
  video,
  journal,
  journalActions,
  rest,
  settings,
  finishVideo,
  finishList,
  noteEditor,
  noteSaved,
}

Future<Widget> activeWorkoutScene(
  Map<String, ImageProvider> photos, {
  WorkoutSceneMode mode = WorkoutSceneMode.list,
  bool historyThroughNovember13 = false,
}) async {
  final video =
      mode != WorkoutSceneMode.listRest &&
      mode != WorkoutSceneMode.listStart &&
      mode != WorkoutSceneMode.listComplete &&
      mode != WorkoutSceneMode.listLeave &&
      mode != WorkoutSceneMode.listHistory &&
      mode != WorkoutSceneMode.list &&
      mode != WorkoutSceneMode.finishList;
  final journal =
      mode == WorkoutSceneMode.journal ||
      mode == WorkoutSceneMode.journalActions ||
      mode == WorkoutSceneMode.noteEditor ||
      mode == WorkoutSceneMode.noteSaved;
  final starting = mode == WorkoutSceneMode.listStart || mode == WorkoutSceneMode.listLeave;
  final listRest = mode == WorkoutSceneMode.listRest;
  final resting = mode == WorkoutSceneMode.rest || listRest;
  final (workout, exercises) = await buildWorkoutSceneData(
    photos,
    initialList: starting,
    finishList: mode == WorkoutSceneMode.finishList,
    allSetsLogged: mode == WorkoutSceneMode.listComplete,
    video: video,
    journal: journal,
    resting: resting,
    listRest: listRest,
    videoOverview: mode == WorkoutSceneMode.video,
    savedNote: mode == WorkoutSceneMode.noteSaved,
  );
  final state = WorkoutPresentationViewState(
    params: WorkoutInitialParams(workoutId: workout.id, workoutTitle: workout.title, exercises: exercises),
    workout: workout,
    exerciseHistory: journal || mode == WorkoutSceneMode.listHistory
        ? {exercises[1].exercise.id: _journalHistory(throughNovember13: historyThroughNovember13)}
        : const {},
    exerciseIndex: starting
        ? 0
        : resting
        ? 2
        : video
        ? 1
        : 3,
    setIndex: video ? 1 : 0,
    phase: resting ? WorkoutPhase.rest : WorkoutPhase.set,
    isCollapsed: false,
    seconds: resting ? 112 : 0,
    restDuration: resting ? 135 : 0,
    showsRecordedSet: resting || mode == WorkoutSceneMode.listComplete,
  );

  Widget videoPage(BuildContext context) => WorkoutVideoView(
    viewModel: _WorkoutActions(state, context),
    setsForExercise: (id) => _ExerciseLog(ExerciseSetsPresentationViewState.initial(id, state)),
  );
  Widget page(BuildContext context) => video
      ? videoPage(context)
      : WorkoutListView(
          state: state,
          viewModel: _WorkoutActions(state, context),
          onOpenExercise: (_) {},
          setsForExercise: (id) => _ExerciseLog(ExerciseSetsPresentationViewState.initial(id, state)),
        );
  final modal = [
    WorkoutSceneMode.listLeave,
    WorkoutSceneMode.listHistory,
    WorkoutSceneMode.noteEditor,
    WorkoutSceneMode.settings,
    WorkoutSceneMode.journalActions,
    WorkoutSceneMode.finishVideo,
    WorkoutSceneMode.finishList,
  ].contains(mode);
  return Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        padding: EdgeInsets.only(top: 44, bottom: mode == WorkoutSceneMode.noteEditor ? 0 : 34),
        viewInsets: mode == WorkoutSceneMode.noteEditor ? const EdgeInsets.only(bottom: 305) : EdgeInsets.zero,
      ),
      child: Theme(
        data: fitTheme(),
        child: modal
            ? Navigator(onGenerateRoute: (_) => MaterialPageRoute<void>(builder: page))
            : Builder(builder: page),
      ),
    ),
  );
}

const activeListSize = Size(393, 2459);
const activeScrolledSize = Size(393, 852);

Future<void> scrollWorkout(WidgetTester tester) async {
  final scroll = tester
      .state<ScrollableState>(
        find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first,
      )
      .position;
  scroll.jumpTo(68);
  await tester.pump();
  final progress = tester.widget<UiKitWorkoutProgress>(find.byType(UiKitWorkoutProgress));
  expect(progress.collapse, closeTo(.5, .01));
  scroll.jumpTo(1009);
  await tester.pumpAndSettle();
  expect(tester.widget<UiKitWorkoutProgress>(find.byType(UiKitWorkoutProgress)).collapse, 1);
}

Future<(Workout, List<WorkoutExercise>)> buildWorkoutSceneData(
  Map<String, ImageProvider> photos, {
  bool initialList = false,
  bool finishList = false,
  bool allSetsLogged = false,
  bool listRest = false,
  bool video = false,
  bool journal = false,
  bool resting = false,
  bool savedNote = false,
  bool videoOverview = false,
  DateTime? completedAt,
  String? programId,
}) async {
  final completed = completedAt != null;
  final start = completedAt ?? DateTime.utc(2026);
  final items = [
    ('cat_cow', 'Cat-cow', 'warmup', null, 45, 5, null, 0),
    ('deadlift', 'Romanian deadlift', 'working', 72, null, 10, 'a', 135),
    ('goblet', 'Goblet squat', 'working', 60, null, 10, 'a', 135),
    ('squat_hold', 'Squat hold', 'working', null, null, 15, null, 135),
    ('kickback', 'Cable kickback', 'working', 72, null, 10, 'b', 105),
    ('abductor', resting ? 'Abductor' : 'Abductor machine', 'working', 60, null, resting ? 15 : 10, 'b', 135),
    ('stretch', 'Stretching', 'cooldown', null, 120, 3, null, 0),
  ];
  final exercises = <WorkoutExercise>[];
  final executions = <WorkoutExerciseExecution>[];
  for (final (id, title, kind, kg, seconds, reps, superset, rest) in items) {
    final planned = PlannedExercise(
      id: id,
      exerciseId: id,
      position: exercises.length,
      restSeconds: rest,
      supersetId: superset,
      sets: [
        for (var i = 0; i < (kind == 'working' ? 3 : 1); i++)
          PlannedSet(
            id: '$id-$i',
            position: i,
            kind: kind,
            targetDurationSec: seconds,
            targetWeightKg: kg,
            reps: reps,
          ),
      ],
    );
    final url = 'https://workout.invalid/$id';
    exercises.add(
      WorkoutExercise(
        planned,
        Exercise(
          id: id,
          name: title,
          measurementType: completed && seconds != null ? 'duration' : 'reps',
          categoryId: 0,
          muscles: const [],
          imageUrl: url,
          videoUrl: video ? '$url.mp4' : null,
          instructionText: 'Keep your back straight.',
        ),
      ),
    );
    final recordedSets = planned.sets.where((set) {
      if (initialList) return false;
      if (completed || allSetsLogged) return true;
      if (listRest) return kind == 'warmup' || (superset == 'a' && set.position == 0);
      if (resting || finishList) return kind == 'warmup' || (superset == 'a' && set.position < 2);
      if (kind == 'warmup') return true;
      if (journal || videoOverview) return superset == 'a' && set.position == 0;
      return superset == 'a' && (!video || journal || set.position != (id == 'deadlift' ? 1 : 2));
    });
    if (recordedSets.isNotEmpty) {
      executions.add(
        WorkoutExerciseExecution(
          id: id,
          plannedExerciseId: id,
          notes: savedNote && id == 'deadlift'
              ? 'Keep back flat, bar close to legs. Straps after set 2  grip gives out first. Seat/rack on 4. If lower back tightens, drop to 68 kg.'
              : null,
          actualExerciseId: id,
          outcome: 'performed',
          sets: [
            for (final set in recordedSets)
              WorkoutSetExecution(
                id: set.id,
                plannedSetId: set.id,
                kind: kind,
                weightKg: kg,
                repetitions: reps,
                durationSec: seconds,
                outcome: ((!completed && !allSetsLogged) || superset == 'a') && (!video || journal) && set.position == 2
                    ? WorkoutSetOutcome.skipped
                    : WorkoutSetOutcome.performed,
              ),
          ],
        ),
      );
    }

    final codec = await ui.instantiateImageCodec((photos[id]! as MemoryImage).bytes);
    final frame = await codec.getNextFrame();
    codec.dispose();
    PaintingBinding.instance.imageCache.putIfAbsent(
      CachedNetworkImageProvider(url),
      () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: frame.image))),
    );
  }
  final workout = Workout(
    templateId: 't',
    programId: programId,
    id: 'test',
    title: 'Legs & glutes',
    status: completed ? 'finished' : 'in_progress',
    exercises: [for (final item in exercises) item.exercise],
    startedAt: start,
    finishedAt: start.add(
      initialList
          ? const Duration(seconds: 12)
          : completed || allSetsLogged
          ? const Duration(minutes: 52, seconds: 18)
          : listRest
          ? const Duration(minutes: 6, seconds: 12)
          : resting
          ? const Duration(minutes: 10, seconds: 5)
          : videoOverview
          ? const Duration(minutes: 8, seconds: 30)
          : const Duration(minutes: 18, seconds: 24),
    ),
    plan: [for (final e in exercises) e.planned],
    executions: executions,
  );
  return (workout, exercises);
}

Future<void> openListHistory(WidgetTester tester, {required bool allSessions}) async {
  final card = find.widgetWithText(UiKitActiveExerciseCard, 'Romanian deadlift');
  final menu = find.descendant(of: card, matching: find.byTooltip('Exercise actions'));
  await tester.ensureVisible(menu);
  await tester.tap(menu);
  await tester.pumpAndSettle();
  expect(find.text('See all sessions'), findsOneWidget);
  if (allSessions) {
    await tester.tap(find.text('See all sessions'));
    await tester.pumpAndSettle();
    expect(find.text('ALL SESSIONS · 5'), findsOneWidget);
  }
}

Future<void> scrollToRoundRest(WidgetTester tester) async {
  final scroll = tester.state<ScrollableState>(
    find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first,
  );
  scroll.position.jumpTo(394);
  await tester.pumpAndSettle();
}
