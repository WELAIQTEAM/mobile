import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/planned_exercise.dart';
import 'package:fitai/features/workouts/domain/model/planned_set.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_exercise_execution.dart';
import 'package:fitai/features/workouts/domain/model/workout_set_outcome.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_view_model.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_initial_params.dart';
import 'journal_golden_scene.dart';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_components.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_page.dart';
import 'package:fitai/features/workouts/workout_completion/workout_completion_presentation_view_state.dart';
import 'package:flutter/material.dart';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'local_uikit_goldens.dart';

class _Summary implements WorkoutCompletionViewState {
  const _Summary({this.countInStats = true, this.saving = false});
  @override
  int get done => 15;
  @override
  int get total => 17;
  @override
  int get reps => 186;
  @override
  num get volume => 4320;
  @override
  String get time => '52:18';
  @override
  String get eyebrow => 'Week 1 · Session 1 of 3';
  @override
  String get subtitle => 'Legs & glutes · Tue, 10 Dec';
  @override
  final bool countInStats;
  @override
  bool get canSave => !saving;
  @override
  final bool saving;
  @override
  List<CompletionBest> get bests => const [
    (title: 'Romanian deadlift · 72 kg × 10', detail: '+4 kg vs last time'),
    (title: 'Goblet squat +2 kg', detail: ''),
  ];
  @override
  List<CompletionMuscle> get muscles => const [
    (id: 1, name: 'Glutes', fraction: .42),
    (id: 2, name: 'Hamstrings', fraction: .31),
    (id: 3, name: 'Quads · Calves', fraction: .27),
  ];
}

class _CapturedSession extends AppCubit<WorkoutCompletionViewState> implements WorkoutCompletionViewModel {
  _CapturedSession(super.initialState);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _completionPage(String scenario) {
  final start = DateTime(2024, 12, 10, 12);
  final workout = Workout(
    id: 'legs',
    title: 'Legs & glutes',
    status: 'in_progress',
    startedAt: start,
    plan: [
      PlannedExercise(
        id: 'plan',
        exerciseId: 'legs',
        position: 0,
        sets: [
          for (var i = 0; i < 17; i++) PlannedSet(id: 'set-$i', position: i, kind: 'working'),
        ],
      ),
    ],
    executions: [
      WorkoutExerciseExecution(
        id: 'exercise',
        plannedExerciseId: 'plan',
        actualExerciseId: 'legs',
        outcome: 'performed',
        sets: [
          for (var i = 0; i < 15; i++)
            WorkoutSetExecution(
              id: 'log-$i',
              plannedSetId: 'set-$i',
              kind: 'working',
              outcome: WorkoutSetOutcome.performed,
              repetitions: i < 6 ? 10 : 14,
              weightKg: i < 6 ? 72 : null,
            ),
        ],
      ),
    ],
  );
  final params = WorkoutCompletionInitialParams(
    workout: workout,
    endedAt: start.add(const Duration(minutes: 52, seconds: 18)),
  );
  const example = _Summary();
  final state = WorkoutCompletionPresentationViewState.initial(params).copyWith(
    muscles: example.muscles,
    bests: example.bests,
    countInStats: scenario != 'completion_stats_off',
    saveStatus: scenario == 'completion_saving' ? const FutureResult.pending() : const FutureResult.empty(),
  );
  expect([state.done, state.total, state.reps, state.volume, state.time], [15, 17, 186, 4320, '52:18']);
  getIt.registerFactoryParam<WorkoutCompletionViewModel, WorkoutCompletionInitialParams, dynamic>(
    (_, _) => _CapturedSession(state),
  );
  addTearDown(() => getIt.unregister<WorkoutCompletionViewModel>());
  return WorkoutCompletionPage(initialParams: params);
}

void main() {
  const enabled = bool.fromEnvironment('UIKIT_GOLDENS');
  if (enabled) JournalGoldenBinding();
  setUpAll(() async {
    if (enabled) await loadJournalGoldenFonts();
  });
  for (final (name, type) in [
    ('completion_full', WorkoutCompletionLayout),
    ('completion_leave', WorkoutCompletionLayout),
    ('completion_stats_off', WorkoutCompletionLayout),
    ('completion_saving', WorkoutCompletionLayout),
    ('completion_summary', WorkoutCompletionLayout),
    ('completion_ring', CompletionRing),
    ('completion_metrics', CompletionMetrics),
    ('completion_records', CompletionRecords),
    ('completion_muscles', CompletionMuscles),
    ('completion_stats', CompletionStatsToggle),
  ]) {
    for (final flat in [
      false,
      if (['completion_full', 'completion_leave'].contains(name)) true,
    ]) {
      final scenario = flat ? '${name}_flat' : name;
      testWidgets(scenario, (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(393, 1116);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        await tester.runAsync(() async {
          for (var i = 0; i < 2; i++) {
            final provider = CachedNetworkImageProvider('https://mindoo.ru/static/muscles/${i + 1}.png');
            final codec = await ui.instantiateImageCodec(
              File('test/uikit/fixtures/completion_muscle_$i.png').readAsBytesSync(),
            );
            final image = (await codec.getNextFrame()).image;
            codec.dispose();
            PaintingBinding.instance.imageCache.putIfAbsent(
              provider,
              () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: image))),
            );
          }
        });
        await pumpJournalFrame(
          tester,
          name == 'completion_leave' ? 852 : 1116,
          ['completion_full', 'completion_leave', 'completion_stats_off', 'completion_saving'].contains(name)
              ? _completionPage(name)
              : WorkoutCompletionLayout(
                  state: _Summary(countInStats: name != 'completion_stats_off', saving: name == 'completion_saving'),
                  onClose: () {},
                  onShare: (_) {},
                  onSave: () {},
                  onReview: () {},
                  onCountChanged: (_) {},
                ),
        );
        if (name == 'completion_saving') {
          await tester.pump(const Duration(milliseconds: 100));
        } else {
          await tester.pumpAndSettle();
        }
        if (name == 'completion_leave') {
          await tester.tap(find.byTooltip('Close'));
          await tester.pumpAndSettle();
        }
        if (['completion_full', 'completion_leave', 'completion_stats_off', 'completion_saving'].contains(name)) {
          if (flat) await flattenJournalMaterials(tester);
          await expectUIKitGolden(find.byKey(journalFrame), scenario, folder: 'pages/WorkoutCompletionPage');
          return;
        }
        final dimensions = File('test/uikit/.goldens/${uiKitGoldenFolder(name)}/${name}_figma.png').readAsBytesSync();
        final header = ByteData.sublistView(dimensions);
        final origin = type == WorkoutCompletionLayout ? const Offset(0, 100) : tester.getTopLeft(find.byType(type));
        await expectUIKitGolden(
          find.byKey(journalFrame),
          name,
          region: origin & Size(header.getUint32(16).toDouble(), header.getUint32(20).toDouble()),
        );
      }, skip: !enabled || (!autoUpdateGoldenFiles && ['completion_saving', 'completion_stats_off'].contains(name)));
    }
  }
}
