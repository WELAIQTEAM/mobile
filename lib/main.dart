import 'package:fitai/app.dart';
import 'package:fitai/core/config/app_environment.dart';
import 'package:fitai/core/data/api_endpoints.dart';
import 'package:fitai/dependency_injection/app_component.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await LiquidGlassWidgets.initialize();
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
  final sharedPreferences = await SharedPreferences.getInstance();
  final endpoints = ApiEndpoints.forEnvironment(
    kReleaseMode || kProfileMode ? AppEnvironment.production : AppEnvironment.development,
  );
  configureDependencies(
    apiEndpoints: endpoints,
    sharedPreferences: sharedPreferences,
  );

  runApp(const FitAiApp());

  // runApp(
  //   LiquidGlassWidgets.wrap(
  //     child: const FitAiApp(),
  //     brightnessResolver: Theme.maybeBrightnessOf,
  //   ),
  // );
}
