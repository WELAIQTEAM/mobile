import 'package:fitai/app.dart';
import 'package:fitai/core/data/api_endpoints.dart';
import 'package:fitai/dependency_injection/app_component.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final sharedPreferences = await SharedPreferences.getInstance();
  configureDependencies(
    apiEndpoints: ApiEndpoints.production(),
    sharedPreferences: sharedPreferences,
  );
  runApp(const FitAiApp());
}
