import 'package:fitai/core/domain/model/api_error.dart';

enum GetProfileFailureType { notFound, unknown }

class GetProfileFailure {
  const GetProfileFailure.notFound(this.error) : type = GetProfileFailureType.notFound;
  const GetProfileFailure.unknown(this.error) : type = GetProfileFailureType.unknown;
  final GetProfileFailureType type;
  final ApiError error;
}
