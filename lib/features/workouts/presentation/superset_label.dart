String supersetRoundLabel(int count) {
  final lastTwo = count % 100;
  if (lastTwo >= 11 && lastTwo <= 14) return 'кругов';
  return switch (count % 10) {
    1 => 'круг',
    2 || 3 || 4 => 'круга',
    _ => 'кругов',
  };
}
