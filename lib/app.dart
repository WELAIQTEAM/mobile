import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:talker_flutter/talker_flutter.dart';

class FitAiApp extends StatelessWidget {
  const FitAiApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    showPerformanceOverlay:
        (kProfileMode || kDebugMode) && const bool.fromEnvironment('SHOW_PERFORMANCE_OVERLAY', defaultValue: true),
    title: 'FitAI',
    theme: fitTheme(),
    routerConfig: getIt<GoRouter>(),
    builder: (context, child) {
      final content = kDebugMode
          ? _TalkerOverlay(child: child ?? const SizedBox.shrink())
          : child ?? const SizedBox.shrink();
      if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return content;
      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: Colors.transparent,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.light,
          systemNavigationBarContrastEnforced: false,
        ),
        child: content,
      );
    },
  );
}

class _TalkerOverlay extends StatefulWidget {
  const _TalkerOverlay({required this.child});

  final Widget child;

  @override
  State<_TalkerOverlay> createState() => _TalkerOverlayState();
}

class _TalkerOverlayState extends State<_TalkerOverlay> {
  bool _isPanelOpen = false;

  Future<void> _openPanel() async {
    final navigator = rootNavigatorKey.currentState;
    if (navigator == null || _isPanelOpen) return;
    setState(() => _isPanelOpen = true);
    try {
      await navigator.push<void>(
        MaterialPageRoute<void>(
          builder: (_) => TalkerScreen(talker: getIt<Talker>()),
        ),
      );
    } finally {
      if (mounted) setState(() => _isPanelOpen = false);
    }
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      if (!_isPanelOpen)
        Positioned(
          top: MediaQuery.paddingOf(context).top + 4,
          right: 4,
          child: Material(
            color: Colors.black54,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: _openPanel,
              customBorder: const CircleBorder(),
              child: const SizedBox(
                width: 32,
                height: 32,
                child: Icon(
                  Icons.bug_report_outlined,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
    ],
  );
}
