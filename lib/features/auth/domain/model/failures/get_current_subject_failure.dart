enum GetCurrentSubjectFailureType { unknown }

class GetCurrentSubjectFailure {
  const GetCurrentSubjectFailure.unknown() : type = GetCurrentSubjectFailureType.unknown;
  final GetCurrentSubjectFailureType type;
}
