class Optional<T> {
  const Optional(T value) : _value = value;

  const Optional.empty() : _value = null;

  const Optional.ofNullable(T? value) : _value = value;

  final T? _value;

  T orElse(T defaultValue) => _value ?? defaultValue;

  T? orNull() => _value;

  bool get isPresent => _value != null;
}
