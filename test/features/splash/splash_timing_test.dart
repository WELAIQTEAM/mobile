import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:fitai/features/splash/domain/model/launch_destination.dart';
import 'package:fitai/features/splash/domain/model/resolve_launch_failure.dart';
import 'package:fitai/features/splash/domain/use_cases/resolve_launch_destination_use_case.dart';
import 'package:fitai/features/splash/splash_initial_params.dart';
import 'package:fitai/features/splash/splash_layout.dart';
import 'package:fitai/features/splash/splash_navigator.dart';
import 'package:fitai/features/splash/splash_presentation_view_state.dart';
import 'package:fitai/features/splash/splash_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Resolve extends Fake implements ResolveLaunchDestinationUseCase {
  final response = Completer<Either<ResolveLaunchFailure, LaunchDestination>>();
  @override
  Future<Either<ResolveLaunchFailure, LaunchDestination>> execute() => response.future;
}

class _Navigator extends Fake implements SplashNavigator {
  int opened = 0;
  @override
  void openFirstOpen() => opened++;
  @override
  void openHome() => opened++;
}

void main() {
  test('Home prefetch starts during the animation and cannot hold up navigation', () async {
    final resolver = _Resolve();
    final navigator = _Navigator();
    final prefetch = Completer<void>();
    var requests = 0;
    final vm = SplashViewModel(
      SplashPresentationViewState.initial(const SplashInitialParams()),
      navigator,
      resolver,
      () {
        requests++;
        return prefetch.future;
      },
    )..initialize();
    addTearDown(vm.close);
    resolver.response.complete(right(const LaunchDestination(LaunchDestinationType.home, subject: 'me')));
    await Future<void>.delayed(Duration.zero);
    expect(requests, 1);
    expect(navigator.opened, 0);
    vm.onAnimationFinished();
    await Future<void>.delayed(Duration.zero);
    expect(navigator.opened, 1);
    prefetch.complete();
  });

  for (final slow in [false, true]) {
    testWidgets('Splash waits for the animation and the ${slow ? "slow" : "fast"} response', (tester) async {
      final resolver = _Resolve();
      final navigator = _Navigator();
      final vm = SplashViewModel(SplashPresentationViewState.initial(const SplashInitialParams()), navigator, resolver);
      addTearDown(vm.close);
      vm.initialize();
      await tester.pumpWidget(MaterialApp(home: SplashLayout(onAnimationFinished: vm.onAnimationFinished)));
      await tester.pump();
      final destination = right<ResolveLaunchFailure, LaunchDestination>(
        const LaunchDestination(LaunchDestinationType.firstOpen),
      );
      if (!slow) resolver.response.complete(destination);
      await tester.pump(const Duration(milliseconds: 299));
      expect(navigator.opened, 0);
      // Observe the first display frame after the 300 ms boundary.
      await tester.pump(const Duration(milliseconds: 16));
      if (slow) {
        await tester.pump(const Duration(seconds: 2));
        expect(navigator.opened, 0);
        resolver.response.complete(destination);
      }
      await tester.pump();
      expect(navigator.opened, 1);
    });
  }
}
