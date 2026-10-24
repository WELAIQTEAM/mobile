import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/presentation/fit_theme.dart';

class FitAiApp extends StatelessWidget {
  const FitAiApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'FitAI',
    theme: fitTheme(),
    routerConfig: getIt<GoRouter>(),
  );
}
