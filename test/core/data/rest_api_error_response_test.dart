import 'package:fitai/core/data/rest_api_error_response.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('preserves known fields and camelCase metadata', () {
    final error = RestApiErrorResponse.fromData({
      'code': 'workout.already_in_progress',
      'detail': 'private server wording',
      'meta': {'workoutId': 'abc'},
      'extra': true,
    }, statusCode: 409);
    expect(error.code, 'workout.already_in_progress');
    expect(error.detail, 'private server wording');
    expect(error.metaString('workoutId'), 'abc');
    expect(error.statusCode, 409);
    expect(DisplayableError.fromCause(cause: error, message: 'Ошибка').message, 'Ошибка');
  });

  test('malformed fields are handled independently', () {
    final error = RestApiErrorResponse.fromData({
      'code': 1,
      'detail': null,
      'meta': {'workoutId': 42},
    }, statusCode: 404);
    expect(error.code, isNull);
    expect(error.detail, isNull);
    expect(error.meta, isEmpty);
    expect(error.statusCode, 404);
    expect(RestApiErrorResponse.fromData('<html>').meta, isEmpty);
    expect(RestApiErrorResponse.fromData(null).code, isNull);
  });

  test('unknown codes and empty metadata are retained', () {
    for (final status in [401, 403, 404, 409, 422, 500]) {
      final error = RestApiErrorResponse.fromData({'code': 'future.code', 'meta': {}}, statusCode: status);
      expect(error.code, 'future.code');
      expect(error.meta, isEmpty);
      expect(error.statusCode, status);
    }
  });
}
