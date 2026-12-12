enum GetAccessTokenFailureType { session, unknown }

class GetAccessTokenFailure {
  const GetAccessTokenFailure.session() : type = GetAccessTokenFailureType.session;
  const GetAccessTokenFailure.unknown() : type = GetAccessTokenFailureType.unknown;
  final GetAccessTokenFailureType type;
}
