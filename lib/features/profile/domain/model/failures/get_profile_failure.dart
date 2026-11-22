import 'package:fitai/core/domain/model/api_error.dart';

enum GetProfileFailureType { unknown }

class GetProfileFailure {
  const GetProfileFailure.unknown(this.error) : type = GetProfileFailureType.unknown;
  final GetProfileFailureType type;
  final ApiError error;
}
