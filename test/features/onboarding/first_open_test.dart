import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/core/data/api_endpoints.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/auth/dependency_injection/feature_component.dart' as auth;
import 'package:fitai/features/auth/domain/model/auth_destination.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';
import 'package:fitai/features/auth/domain/use_cases/sign_in_use_case.dart';
import 'package:fitai/features/onboarding/dependency_injection/feature_component.dart' as onboarding;
import 'package:fitai/features/onboarding/first_open/domain/repositories/first_open_repository.dart';
import 'package:fitai/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SignIn extends Fake implements SignInUseCase {
  final calls = <bool>[];
  @override
  Future<Either<AuthFailure, AuthDestination>> execute({required bool register}) {
    calls.add(register);
    return Completer<Either<AuthFailure, AuthDestination>>().future;
  }
}

void main() {
  for (final (label, register) in [('GET STARTED', true), ('I ALREADY HAVE AN ACCOUNT', false)]) {
    testWidgets('$label completes the introduction and opens the chosen authentication flow', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 852);
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final router = createAppRouter();
      final signIn = _SignIn();
      getIt.pushNewScope();
      addTearDown(getIt.popScope);
      addTearDown(router.dispose);
      getIt.registerSingleton<AppNavigator>(AppNavigator(router));
      getIt.registerSingleton<ApiEndpoints>(ApiEndpoints.production());
      getIt.registerSingleton<SharedPreferences>(preferences);
      auth.configureDependencies();
      onboarding.configureDependencies();
      getIt.pushNewScope();
      addTearDown(getIt.popScope);
      getIt.registerSingleton<SignInUseCase>(signIn);
      router.go(FirstOpenRoute.path);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      expect(getIt<FirstOpenRepository>().hasReachedLastStep, right(false));
      await tester.tap(find.text(label));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(getIt<FirstOpenRepository>().hasReachedLastStep, right(true));
      expect(router.routeInformationProvider.value.uri.path, AuthEntryRoute.path);
      expect(signIn.calls, [register]);
    });
  }
}
