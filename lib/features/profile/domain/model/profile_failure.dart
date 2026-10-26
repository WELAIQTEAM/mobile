enum ProfileFailureType { load, notFound, save }

class ProfileFailure {
  const ProfileFailure(this.type, [this.cause]);

  final ProfileFailureType type;
  final Object? cause;
}
