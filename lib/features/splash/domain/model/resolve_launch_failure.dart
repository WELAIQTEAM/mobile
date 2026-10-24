enum ResolveLaunchFailureType { authentication, firstOpenState }

class ResolveLaunchFailure {
  const ResolveLaunchFailure(this.type, [this.cause]);

  final ResolveLaunchFailureType type;
  final Object? cause;
}
