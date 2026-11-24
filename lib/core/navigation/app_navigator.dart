import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/navigation/error_bottom_sheet_route.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// GoRouter-backed navigation API for feature navigators and ViewModels.
class AppNavigator {
  AppNavigator(this.router);

  final GoRouter router;
  bool _isErrorVisible = false;

  Future<void> showError(DisplayableError error) async {
    final context = rootNavigatorKey.currentContext;
    if (error.cancelled || context == null || _isErrorVisible) return;
    _isErrorVisible = true;
    try {
      await showErrorBottomSheet(context, error);
    } finally {
      _isErrorVisible = false;
    }
  }

  void go(String location, {Object? extra}) => router.go(location, extra: extra);

  Future<T?> push<T extends Object?>(String location, {Object? extra}) => router.push<T>(location, extra: extra);

  void replace(String location, {Object? extra}) => router.pushReplacement<void>(location, extra: extra);

  Future<T?> showSheet<T>(Future<T?> Function(BuildContext context) show) async {
    final context = rootNavigatorKey.currentContext;
    if (context == null) return null;
    return show(context);
  }

  bool get canPop => router.canPop();

  void pop<T extends Object?>([T? result]) {
    if (canPop) router.pop<T>(result);
  }
}
