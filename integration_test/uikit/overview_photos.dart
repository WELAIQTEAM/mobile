import 'package:flutter/widgets.dart';
import '../../test/uikit/scenes/overview_design_scene.dart';

Map<String, ImageProvider> deviceOverviewPhotos() => overviewPhotos({
  'cat_cow': const String.fromEnvironment('cat_cow'),
  'deadlift': const String.fromEnvironment('deadlift'),
  'goblet': const String.fromEnvironment('goblet'),
  'squat_hold': const String.fromEnvironment('squat_hold'),
  'kickback': const String.fromEnvironment('kickback'),
  'abductor': const String.fromEnvironment('abductor'),
  'stretch': const String.fromEnvironment('stretch'),
});
