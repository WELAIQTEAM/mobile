import 'package:fitai/core/domain/model/displayable_error.dart';

enum ProfileFailureType { load }

class ProfileFailure implements HasDisplayableError {
  const ProfileFailure(this.type, [this.cause]);

  final ProfileFailureType type;
  final Object? cause;

  @override
  DisplayableError displayableError() =>
      const DisplayableError(message: 'Не удалось загрузить профиль.');
}
