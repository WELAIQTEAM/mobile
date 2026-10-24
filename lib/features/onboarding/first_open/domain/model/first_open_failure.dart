enum FirstOpenFailureType { readProgress, saveProgress }

class FirstOpenFailure {
  const FirstOpenFailure(this.type, [this.cause]);

  final FirstOpenFailureType type;
  final Object? cause;
}
