enum GetProfileIdentityFailureType { unknown }

class GetProfileIdentityFailure {
  const GetProfileIdentityFailure.unknown() : type = GetProfileIdentityFailureType.unknown;
  final GetProfileIdentityFailureType type;
}
