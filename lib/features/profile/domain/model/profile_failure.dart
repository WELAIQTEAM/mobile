import 'package:fitai/core/domain/model/api_error.dart';

enum ProfileFailureType { load, notFound, save }

class ProfileFailure {
  const ProfileFailure(this.type, this.cause);

  final ProfileFailureType type;
  final ApiError cause;
}
