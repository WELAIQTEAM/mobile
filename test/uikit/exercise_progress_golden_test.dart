import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_initial_params.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_page.dart';
import 'package:fitai/features/progress/exercise_progress/exercise_progress_presentation_view_state.dart';

import 'package:fitai/features/progress/exercise_progress/exercise_progress_view_model.dart';
import 'package:fitai/gen/fonts.gen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'local_uikit_goldens.dart';
import 'fixtures/home_progress_scene.dart';

class _Binding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get disableShadows => false;
}

class _Preview extends Fake implements ExerciseProgressViewModel {
  @override
  ExerciseProgressViewState state;
  _Preview(this.state);
  @override
  Stream<ExerciseProgressViewState> get stream => const Stream.empty();
  @override
  void initialize() {}
  @override
  void loadMore() {}
  @override
  Future<void> close() async {}
}

void main() {
  const enabled = bool.fromEnvironment('UIKIT_GOLDENS');
  if (enabled) _Binding();
  final date = DateTime(2026, 11, 20).millisecondsSinceEpoch;
  final points = [
    for (final (i, v) in [60.0, 64.0, 66.0, 68.0, 72.0].indexed)
      ProgressPoint(workoutId: 'w$i', atMs: date - (4 - i) * 7 * 86400000, value: v),
  ];
  final exercise = ExerciseProgress(
    id: 'deadlift',
    name: 'Romanian deadlift',
    metric: const ProgressMetric(type: 'weight', unit: 'kg'),
    imageUrl: 'https://progress.invalid/deadlift',
    firstValue: 60,
    lastValue: 72,
    change: const ProgressChange(absolute: 12, percent: 20),
    chart: points,
  );
  final vm = _Preview(
    ExerciseProgressPresentationViewState(
      exerciseName: exercise.name,
      muscleLabel: 'Glutes · Hamstrings',
      skippedByWorkout: const {'w4': 1},
      historyReps: 150,
      period: ProgressPeriod.month,
      detailsStatus: const FutureResult.success(null),
      setsStatus: const FutureResult.success(null),
      details: ExerciseProgressDetails(
        exercise: exercise,
        workoutCount: 5,
        personalBest: const ProgressBest(setId: '4-0', workoutId: 'w4', weightKg: 72, reps: 10),
      ),
      sets: [
        for (final (i, p) in points.indexed.toList().reversed)
          for (var j = 0; j < (i == 4 ? 2 : 3); j++)
            ProgressSet(
              id: '$i-$j',
              workoutId: p.workoutId,
              workoutTitle: i == 0
                  ? 'First session'
                  : 'Legs & glutes · ${['', 'Intro', 'Week 1', 'Week 2', 'Week 3'][i]}',
              workoutStartedAtMs: p.atMs,
              exercisePosition: 0,
              setPosition: j,
              kind: 'working',
              weightKg: p.value,
              reps: i == 1 && j == 2 ? 8 : 10,
            ),
      ],
    ),
  );
  setUpAll(() async {
    if (!enabled) return;
    getIt.registerFactoryParam<ExerciseProgressViewModel, ExerciseProgressInitialParams, dynamic>((_, _) => vm);
    for (final entry in jsonDecode(await rootBundle.loadString('FontManifest.json'))) {
      final family = entry['family'] as String;
      if (!{FontFamily.firaSansExtraCondensed, FontFamily.onest, 'MaterialIcons'}.contains(family)) continue;
      final loader = FontLoader(family);
      for (final font in entry['fonts']) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  });
  tearDownAll(() async {
    if (enabled) await getIt.unregister<ExerciseProgressViewModel>();
  });
  Future<void> primePictures(WidgetTester tester) async {
    await tester.runAsync(() async {
      for (final (url, file) in [
        (exercise.imageUrl!, 'deadlift'),
      ]) {
        final provider = CachedNetworkImageProvider(url);
        final codec = await ui.instantiateImageCodec(await File('test/uikit/fixtures/$file.png').readAsBytes());
        final image = (await codec.getNextFrame()).image;
        codec.dispose();
        PaintingBinding.instance.imageCache.putIfAbsent(
          provider,
          () => OneFrameImageStreamCompleter(Future.value(ImageInfo(image: image))),
        );
      }
    });
  }

  final ready = vm.state as ExerciseProgressPresentationViewState;
  const params = ExerciseProgressInitialParams(exerciseId: 'deadlift', exerciseName: 'Romanian deadlift');
  final pending = ExerciseProgressPresentationViewState.initial(params);
  final empty = pending.copyWith(
    detailsStatus: const FutureResult.success(null),
    setsStatus: const FutureResult.success(null),
  );
  final states = {
    'exercise_loading': pending,
    'exercise_empty': empty,
    'exercise_retry': empty.copyWith(detailsError: true, setsError: true),
    'exercise_actions': ready,
    'exercise_updating': ready.copyWith(
      detailsStatus: const FutureResult.pending(),
      setsStatus: const FutureResult.pending(),
    ),
    'exercise_load_more': ready.copyWith(hasMore: true),
    for (final period in ProgressPeriod.values.where((p) => p != ProgressPeriod.month))
      'exercise_${period.apiValue}': ExerciseProgressPresentationViewState(
        exerciseName: params.exerciseName,
        period: period,
        detailsStatus: const FutureResult.success(null),
        setsStatus: const FutureResult.success(null),
      ),
  };
  for (final entry in states.entries) {
    testWidgets(entry.key, (tester) async {
      vm.state = entry.value;
      await primePictures(tester);
      addTearDown(() => vm.state = ready);
      await pumpAuditPage(
        tester,
        page: const ExerciseProgressPage(initialParams: params),
        size: const Size(393, 1318),
        animating: entry.key == 'exercise_loading' || entry.key == 'exercise_updating',
      );
      if (entry.key == 'exercise_actions') {
        await tester.tap(find.byTooltip('Exercise actions'));
        await tester.pumpAndSettle();
      }
      await expectUIKitGolden(find.byKey(auditFrame), entry.key, folder: 'pages/ExerciseProgressPage');
      await tester.pumpWidget(const SizedBox());
    }, skip: !enabled || !autoUpdateGoldenFiles);
  }
  for (final entry in {
    'exercise_month': null,
    'exercise_month_flat': null,
    'exercise_progress': const Rect.fromLTWH(0, 44, 393, 1213),
    'exercise_progress_chart': const Rect.fromLTWH(16, 261, 361, 297),
    'exercise_progress_metrics': const Rect.fromLTWH(16, 574, 361, 65),
    'exercise_progress_history': const Rect.fromLTWH(16, 721, 361, 536),
  }.entries) {
    testWidgets(entry.key, (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 1318);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await primePictures(tester);
      if (entry.value == null) {
        await pumpAuditPage(
          tester,
          page: const ExerciseProgressPage(
            initialParams: ExerciseProgressInitialParams(exerciseId: 'deadlift', exerciseName: 'Romanian deadlift'),
          ),
          size: const Size(393, 1318),
        );
        if (entry.key.endsWith('_flat')) await flattenAuditPanels(tester, 20);
        await expectUIKitGolden(find.byKey(auditFrame), entry.key, folder: 'pages/ExerciseProgressPage');
        return;
      }
      const key = Key('progress_screen');
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: fitTheme(),
          home: const MediaQuery(
            data: MediaQueryData(size: Size(393, 1318), padding: EdgeInsets.only(top: 44, bottom: 34)),
            child: RepaintBoundary(
              key: key,
              child: ExerciseProgressPage(
                initialParams: ExerciseProgressInitialParams(exerciseId: 'deadlift', exerciseName: 'Romanian deadlift'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectUIKitGolden(find.byKey(key), entry.key, region: entry.value);
    }, skip: !enabled);
  }
}
