import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/rendering.dart' show OffsetLayer, RenderBox, RenderRepaintBoundary;
import 'package:flutter/foundation.dart' show FlutterError;
import 'package:flutter_test/flutter_test.dart';

import 'typography_capture.dart';

/// Folder names match the production Dart classes. Multiple captures of one
/// widget share a folder and keep their scenario names as filename prefixes.
String uiKitGoldenFolder(String name) => switch (name) {
  'completion_metrics' => 'components/CompletionMetrics',
  'completion_muscles' || 'progress_muscles' => 'components/CompletionMuscles',
  'completion_records' => 'components/CompletionRecords',
  'completion_ring' => 'components/CompletionRing',
  'completion_stats' => 'components/CompletionStatsToggle',
  'exercise_progress_chart' => 'components/ExerciseHistoryChart',
  'exercise_progress_history' => 'components/ExerciseHistorySession',
  'home_header' => 'components/HomeCollapsingHeader',
  'home_featured' || 'today_card' => 'components/HomeFeaturedWorkoutCard',
  'home_days' || 'home_week' || 'home_week_isolated' => 'components/HomeWeekCalendar',
  'home_workouts' => 'components/HomeWorkoutSections',
  'progress_exercises' => 'components/ProgressExerciseList',
  'exercise_progress_metrics' => 'components/ProgressMetricStrip',
  'progress_metrics' => 'components/ProgressMetrics',
  'progress_record' => 'components/ProgressRecordCard',
  'progress_volume' => 'components/ProgressVolumeCard',
  'exercise_sheet' => 'components/UiKitActionSheet',
  'active_exercise_head' || 'active_exercise_head_scene' => 'components/UiKitExerciseItem',
  'active_exercise' || 'active_exercise_current' => 'components/UiKitActiveExerciseCard',
  'superset_surface' => 'components/UiKitGradientSurface',
  'active_superset' => 'components/UiKitActiveSuperset',
  'home_nav' => 'components/UiKitBottomNavigation',
  'active_button' || 'overview_button' || 'overview_start' || 'overview_add' => 'components/UiKitButton',
  'overview_exercise' => 'components/UiKitExerciseCard',
  'glass_panel' => 'components/UiKitGlassPanel',
  'overview_superset' => 'components/UiKitOverviewSuperset',
  'active_set_log' => 'components/UiKitSetLog',
  'active_set_completed' ||
  'active_set_current' ||
  'active_set_waiting' ||
  'active_set_skipped' => 'components/UiKitSetRow',
  'sheet_action' => 'components/UiKitSheetActionTile',
  'sheet_actions' => 'components/UiKitSheetActions',
  'sheet_exercise' => 'components/UiKitSheetExerciseHeader',
  'available_card' || 'home_completed' || 'up_next' => 'components/UiKitWorkoutCard',
  'active_progress' => 'components/UiKitWorkoutProgress',
  'active_scale' => 'components/UiKitWorkoutScale',
  'active_warmup' => 'components/WorkoutExerciseGroups',
  'active_compact_header' => 'components/WorkoutListAppBar',
  'overview_chips' || 'overview_hero' => 'components/WorkoutOverviewLayout',
  'video_dock' => 'components/WorkoutVideoDock',
  'video_header' => 'components/WorkoutVideoHeader',
  'video_mode' => 'components/WorkoutVideoModeSelector',
  'video_title' => 'components/WorkoutVideoTitle',
  'rest_next' => 'components/_NextCard',
  'rest_timer' => 'components/_RestClock',
  'overview_stages' => 'components/_StageTrack',
  'exercise_progress' => 'pages/ExerciseProgressPage',
  'home_screen' => 'pages/HomePage',
  'progress_screen' => 'pages/ProgressPage',
  'completion_summary' => 'pages/WorkoutCompletionPage',
  'journal_edit' || 'journal_history' || 'journal_share' => 'pages/WorkoutJournalDetailsPage',
  'active_screen' || 'active_scrolled' || 'workout_flat' || 'workout_styled' => 'pages/WorkoutListView',
  'overview_screen' || 'exercise_sheet_modal' => 'pages/WorkoutOverviewPage',
  'rest_screen' => 'pages/WorkoutRestView',
  'video_workout' || 'workout_journal' || 'workout_journal_scrolled' => 'pages/WorkoutVideoView',
  _ => throw ArgumentError.value(name, 'name', 'Register the production page or component in uiKitGoldenFolder'),
};

Future<void> expectUIKitGolden(Finder finder, String name, {Rect? region, String? folder}) async {
  final original = goldenFileComparator as LocalFileComparator;
  goldenFileComparator = _UIKitGoldenComparator(
    original.basedir.resolve('.goldens/${folder ?? uiKitGoldenFolder(name)}/golden_test.dart'),
  );
  try {
    if (const bool.fromEnvironment('UIKIT_TYPOGRAPHY') && region == null) {
      captureTypography(finder.evaluate().single.renderObject! as RenderBox, name);
    }
    final suffix = autoUpdateGoldenFiles ? 'flutter' : 'figma';
    final matcher = matchesGoldenFile('${name}_$suffix.png');
    if (region == null) {
      await expectLater(finder, matcher);
    } else {
      final boundary = finder.evaluate().single.renderObject! as RenderRepaintBoundary;
      final image = await (boundary.debugLayer! as OffsetLayer).toImage(region);
      try {
        await expectLater(image, matcher);
      } finally {
        image.dispose();
      }
    }
  } finally {
    goldenFileComparator = original;
  }
}

class _UIKitGoldenComparator extends LocalFileComparator {
  _UIKitGoldenComparator(super.testFile);

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final figmaBytes = await getGoldenBytes(golden);
    final report = await _writeComparison(_componentName(golden), imageBytes);

    final result = await GoldenFileComparator.compareLists(imageBytes, figmaBytes);
    try {
      final diagnostics = await _diagnostics(result, golden, report);
      if (report['figma_passed'] == true) return true;
      throw FlutterError(diagnostics);
    } finally {
      result.dispose();
    }
  }

  Future<Map<String, dynamic>> _writeComparison(String name, Uint8List flutterBytes) async {
    await File.fromUri(basedir.resolve('${name}_flutter.png')).writeAsBytes(flutterBytes);
    final comparison = File.fromUri(basedir.resolve('${name}_comparison.png'));
    final reporter = File('tool/golden_report.py').absolute;
    final result = await Process.run('python3', [reporter.path, comparison.path]);
    if (result.exitCode != 0) {
      throw FlutterError('Golden diagnostic failed for $name:\n${result.stderr}');
    }
    final reportFile = File.fromUri(basedir.resolve('${name}_comparison.json'));
    return jsonDecode(await reportFile.readAsString()) as Map<String, dynamic>;
  }

  Future<String> _diagnostics(ComparisonResult result, Uri golden, Map<String, dynamic> report) async {
    final name = _componentName(golden);
    final score = report['visual_error_pct'] as num?;
    final summary = score == null
        ? 'Image sizes differ: ${report['figma_size']} vs ${report['flutter_size']}'
        : 'Figma error (channel delta > ${report['channel_tolerance']}): ${score.toStringAsFixed(4)}%, limit ${report['figma_limit_pct']}%';
    final message = 'Golden "$golden": $summary. Strict comparison: ${result.error}';
    final diffs = result.diffs;
    if (diffs == null) return message;

    const outputs = {'isolatedDiff': 'diff', 'maskedDiff': 'diff_overlay'};
    for (final entry in outputs.entries) {
      final image = diffs[entry.key];
      if (image != null) await _writePng(basedir.resolve('${name}_${entry.value}.png'), image);
    }
    return '$message\nComparison: ${basedir.toFilePath()}${name}_comparison.png\nReport: ${basedir.toFilePath()}${name}_comparison.json';
  }
}

String _componentName(Uri golden) => golden.pathSegments.last.replaceFirst(RegExp(r'_figma\.png$'), '');

Future<void> _writePng(Uri destination, Image image) async {
  final data = (await image.toByteData(format: ImageByteFormat.png))!;
  await File.fromUri(destination).writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
}
