import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/features/progress/domain/model/progress_data.dart';
import 'package:fitai/features/progress/domain/model/progress_period.dart';
import 'package:fitai/features/progress/progress/progress_initial_params.dart';
import 'package:fitai/features/progress/progress/progress_page.dart';
import 'package:fitai/features/progress/progress/progress_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_statistics.dart';
import 'package:fitai/features/progress/progress/progress_view_model.dart';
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

class _Preview extends Fake implements ProgressViewModel {
  @override
  ProgressViewState state;
  _Preview(this.state);
  @override
  Stream<ProgressViewState> get stream => const Stream.empty();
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
  final exercises = [
    for (final (i, v) in [
      ('Romanian deadlift', 60.0, 72.0, 'deadlift'),
      ('Goblet squat', 50.0, 60.0, 'goblet'),
      ('Abductor machine', 50.0, 60.0, 'abductor'),
      ('Cable kickback', 15.0, 20.0, 'kickback'),
    ].indexed)
      ExerciseProgress(
        id: v.$4,
        name: v.$1,
        metric: const ProgressMetric(type: 'weight', unit: 'kg'),
        chart: [],
        firstValue: v.$2,
        lastValue: v.$3,
        imageUrl: 'https://progress.invalid/${v.$4}',
        change: ProgressChange(absolute: v.$3 - v.$2, percent: 20 - i.toDouble()),
      ),
  ];
  final vm = _Preview(
    ProgressPresentationViewState(
      period: ProgressPeriod.month,
      exercises: [
        ...exercises,
        for (var i = 0; i < 8; i++)
          ExerciseProgress(
            id: 'other$i',
            name: 'Exercise $i',
            metric: const ProgressMetric(type: 'reps', unit: 'reps'),
            chart: const [],
          ),
      ],
      summaryStatus: const FutureResult.success(null),
      listStatus: const FutureResult.success(null),
      summary: ProgressSummary(
        range: ProgressRange(fromMs: date - 30 * 86400000, toMs: date),
        totalLiftedKg: 13200,
        changePercent: 18,
        best: exercises,
        chart: [
          for (final (i, v) in [11200.0, 11800.0, 12400.0, 12400.0, 13200.0].indexed)
            ProgressInterval(fromMs: date - (4 - i) * 7 * 86400000, toMs: date - (3 - i) * 7 * 86400000, valueKg: v),
        ],
      ),
      statistics: const ProgressStatistics(
        workouts: 12,
        sets: 186,
        streak: 3,
        records: 4,
        latest: (
          exerciseId: 'deadlift',
          exerciseName: 'Romanian deadlift',
          title: 'Romanian deadlift · 72 kg × 10',
          detail: 'Latest: Fri, 20 Nov · +4 kg',
        ),
        muscles: [
          (id: 1, name: 'Glutes', fraction: .42),
          (id: 2, name: 'Hamstrings', fraction: .31),
          (id: 3, name: 'Quads · Calves', fraction: .27),
        ],
        averages: [11200, 11800, 12400, 12400, 13200],
      ),
    ),
  );
  setUpAll(() async {
    if (!enabled) return;
    getIt.registerFactoryParam<ProgressViewModel, ProgressInitialParams, dynamic>((_, _) => vm);
    for (final entry in jsonDecode(await rootBundle.loadString('FontManifest.json'))) {
      final family = entry['family'] as String;
      if (!{FontFamily.firaSansExtraCondensed, FontFamily.onest, FontFamily.sora, 'MaterialIcons'}.contains(family)) {
        continue;
      }
      final loader = FontLoader(family);
      for (final font in entry['fonts']) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  });
  tearDownAll(() async {
    if (enabled) await getIt.unregister<ProgressViewModel>();
  });
  Future<void> primePictures(WidgetTester tester) async {
    await tester.runAsync(() async {
      for (final (url, file) in [
        ...exercises.map((e) => (e.imageUrl!, e.id)),
        for (var i = 0; i < 2; i++) ('https://mindoo.ru/static/muscles/${i + 1}.png', 'completion_muscle_$i'),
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

  final ready = vm.state as ProgressPresentationViewState;
  final pending = ProgressPresentationViewState.initial(const ProgressInitialParams());
  final empty = pending.copyWith(
    summaryStatus: const FutureResult.success(null),
    listStatus: const FutureResult.success(null),
  );
  final states = {
    'progress_loading': pending,
    'progress_empty': empty,
    'progress_retry': empty.copyWith(listError: true, summaryError: true, statisticsError: true),
    'progress_expanded': ready.copyWith(expanded: true),
    'progress_load_more': ready.copyWith(expanded: true, hasMore: true),
    'progress_updating': ready.copyWith(
      summaryStatus: const FutureResult.pending(),
      listStatus: const FutureResult.pending(),
    ),
    for (final period in ProgressPeriod.values.where((p) => p != ProgressPeriod.month))
      'progress_${period.apiValue}': empty.copyWith(period: period),
  };
  for (final entry in states.entries) {
    testWidgets(entry.key, (tester) async {
      vm.state = entry.value;
      await primePictures(tester);
      addTearDown(() => vm.state = ready);
      await pumpAuditPage(
        tester,
        page: const ProgressPage(initialParams: ProgressInitialParams()),
        size: const Size(393, 1537),
        navigationIndex: 2,
        animating: entry.key == 'progress_loading' || entry.key == 'progress_updating',
      );
      if (entry.key == 'progress_load_more') {
        await tester.drag(find.byType(ListView).first, const Offset(0, -1200));
        await tester.pumpAndSettle();
      }
      await expectUIKitGolden(find.byKey(auditFrame), entry.key, folder: 'pages/ProgressPage');
      await tester.pumpWidget(const SizedBox());
    }, skip: !enabled || !autoUpdateGoldenFiles);
  }
  for (final entry in {
    'progress_month': null,
    'progress_month_flat': null,
    'progress_screen': const Rect.fromLTWH(0, 44, 393, 1374),
    'progress_volume': const Rect.fromLTWH(16, 206, 361, 298),
    'progress_metrics': const Rect.fromLTWH(16, 519, 361, 65),
    'progress_record': const Rect.fromLTWH(16, 666, 361, 89),
    'progress_exercises': const Rect.fromLTWH(16, 836, 361, 342),
    'progress_muscles': const Rect.fromLTWH(16, 1260, 361, 158),
  }.entries) {
    testWidgets(entry.key, (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 1537);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await primePictures(tester);
      if (entry.value == null) {
        await pumpAuditPage(
          tester,
          page: const ProgressPage(initialParams: ProgressInitialParams()),
          size: const Size(393, 1537),
          navigationIndex: 2,
        );
        if (entry.key.endsWith('_flat')) await flattenAuditPanels(tester, 6);
        await expectUIKitGolden(find.byKey(auditFrame), entry.key, folder: 'pages/ProgressPage');
        return;
      }
      const key = Key('progress_screen');
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: fitTheme(),
          home: const MediaQuery(
            data: MediaQueryData(size: Size(393, 1537), padding: EdgeInsets.only(top: 44, bottom: 88)),
            child: RepaintBoundary(
              key: key,
              child: ProgressPage(initialParams: ProgressInitialParams()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await expectUIKitGolden(find.byKey(key), entry.key, region: entry.value);
    }, skip: !enabled);
  }
}
