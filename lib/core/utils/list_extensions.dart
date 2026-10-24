List<T> _intersection<T>(Iterable<T> values, Iterable<T> other) =>
    values.toSet().intersection(other.toSet()).toList();

List<T> _subtraction<T>(Iterable<T> values, Iterable<T> other) =>
    values.toSet().difference(other.toSet()).toList();

List<T> _withoutItem<T>(Iterable<T> values, T item) {
  final result = values.toList()..remove(item);
  return result;
}

extension ListExtensions<T> on List<T> {
  List<T> get unmodifiable => List.unmodifiable(this);

  List<T> intersection(List<T> other) => _intersection(this, other);

  List<T> subtraction(Iterable<T> other) => _subtraction(this, other);

  @Deprecated('Use subtraction instead.')
  List<T> subsctruction(Iterable<T> other) => subtraction(other);

  List<T> whereNot(bool Function(T element) test) =>
      map((e) => test(e) ? null : e).whereType<T>().toList();

  List<T> byUpdatingItem({
    required T Function(T) update,
    required bool Function(T) itemFinder,
  }) {
    final index = indexWhere((element) => itemFinder(element));
    final list = [...this];
    if (index != -1) {
      list[index] = update(list[index]);
    }
    return list.unmodifiable;
  }

  List<T> byDeletingItem(T item) => _withoutItem(this, item).unmodifiable;
}

extension SetExtensions<T> on Set<T> {
  Set<T> get unmodifiable => Set.unmodifiable(this);

  List<T> intersection(List<T> other) => _intersection(this, other);

  List<T> subtraction(Iterable<T> other) => _subtraction(this, other);

  @Deprecated('Use subtraction instead.')
  List<T> subsctruction(Iterable<T> other) => subtraction(other);

  List<T> byDeletingItem(T item) => _withoutItem(this, item).unmodifiable;
}
