import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/navigation/app_navigator.dart';
import 'package:fitai/core/navigation/app_routes.dart';
import 'package:fitai/features/onboarding/first_open/first_open_navigator.dart';
import 'package:fitai/features/auth/domain/model/auth_destination.dart';
import 'package:fitai/features/auth/domain/model/auth_failure.dart';
import 'package:fitai/features/auth/domain/use_cases/sign_in_use_case.dart';
import 'package:fitai/features/onboarding/dependency_injection/feature_component.dart' as onboarding;
import 'package:fitai/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _SignIn extends Fake implements SignInUseCase {
  final calls = <bool>[];
  final result = Completer<Either<AuthFailure, AuthDestination>>();
  @override
  Future<Either<AuthFailure, AuthDestination>> execute({required bool register}) {
    calls.add(register);
    return result.future;
  }
}

class _Navigator extends Fake implements FirstOpenNavigator {
  String? destination;
  @override
  void openHome() => destination = HomeRoute.path;
  @override
  void openOnboarding({String? subject}) => destination = '${OnboardingRoute.path}/$subject';
}

void main() {
  for (final (label, register) in [('GET STARTED', true), ('I ALREADY HAVE AN ACCOUNT', false)]) {
    testWidgets('$label opens the chosen authentication flow directly from welcome', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 852);
      addTearDown(tester.view.reset);
      final router = createAppRouter();
      final signIn = _SignIn();
      getIt.pushNewScope();
      addTearDown(getIt.popScope);
      addTearDown(router.dispose);
      getIt.registerSingleton<AppNavigator>(AppNavigator(router));
      final navigator = _Navigator();
      onboarding.configureDependencies();
      getIt.pushNewScope();
      addTearDown(getIt.popScope);
      getIt.registerSingleton<SignInUseCase>(signIn);
      getIt.registerSingleton<FirstOpenNavigator>(navigator);
      router.go(register ? FirstOpenRoute.path : AuthEntryRoute.path);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(router.routeInformationProvider.value.uri.path, FirstOpenRoute.path);
      expect(signIn.calls, [register]);
      // Either entry action can authenticate an account with an existing profile.
      signIn.result.complete(right(AuthDestination(subject: 'user-1', hasProfile: register)));
      await tester.pumpAndSettle();
      expect(navigator.destination, register ? HomeRoute.path : '${OnboardingRoute.path}/user-1');
    });
  }
}
