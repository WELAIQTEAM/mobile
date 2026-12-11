import 'dart:math';

final _random = Random();

/// Samples a delay uniformly within plus or minus [fraction] of [interval].
Duration withJitter(Duration interval, {required double fraction}) {
  assert(!interval.isNegative && fraction >= 0 && fraction <= 1);
  final factor = 1 + (2 * _random.nextDouble() - 1) * fraction;
  return Duration(microseconds: (interval.inMicroseconds * factor).round());
}
