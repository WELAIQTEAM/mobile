import 'dart:io' show HttpDate;
import 'package:dio/dio.dart';
import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/dio_service.dart';
import 'package:fitai/core/data/rest_api_error_response.dart';
import 'package:fitai/core/data/rest_api_transport_failure.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<Object> request(Interceptor interceptor) async {
    final client = Dio(BaseOptions(baseUrl: 'https://example.test'));
    final service = DioService(client: client, interceptors: [interceptor]);
    final result = await service.get<Object, String>(
      services: ApiServices.workouts,
      method: '',
      mappingFunc: (data) => data as String,
      errorMappingFunc: (error) => error,
      httpErrorMappingFunc: (error) => error,
    );
    return result.fold((error) => error, (value) => value);
  }

  test('API clock uses the server Date and ignores a stale response', () async {
    final start = DateTime.utc(2040, 1, 1);
    var responseTime = start;
    final service = DioService(
      client: Dio(),
      interceptors: [
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.resolve(
            Response<String>(
              requestOptions: options,
              statusCode: 200,
              data: 'ok',
              headers: Headers.fromMap({
                'date': [HttpDate.format(responseTime)],
              }),
            ),
          ),
        ),
      ],
    );
    for (final age in [0, 45]) {
      responseTime = start.subtract(Duration(seconds: age));
      await service.get<Object, String>(
        services: ApiServices.workouts,
        method: '',
        mappingFunc: (data) => data as String,
        errorMappingFunc: (error) => error,
        httpErrorMappingFunc: (error) => error,
      );
      expect(service.serverNow().difference(start).inSeconds, inInclusiveRange(0, 2));
    }
  });

  test('parses errors returned and rejected by Dio', () async {
    for (final rejected in [false, true]) {
      final result = await request(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            final response = Response<dynamic>(
              requestOptions: options,
              statusCode: 409,
              data: {
                'code': 'future.conflict',
                'meta': {'workoutId': 'id'},
              },
            );
            if (rejected) {
              handler.reject(
                DioException(requestOptions: options, response: response, type: DioExceptionType.badResponse),
              );
            } else {
              handler.resolve(response);
            }
          },
        ),
      );
      expect(result, isA<RestApiErrorResponse>());
      final error = result as RestApiErrorResponse;
      expect(error.code, 'future.conflict');
      expect(error.metaString('workoutId'), 'id');
      expect(error.statusCode, 409);
    }
  });

  test('classifies response-free Dio errors', () async {
    for (final pair in {
      DioExceptionType.connectionTimeout: RestApiTransportFailureType.timeout,
      DioExceptionType.connectionError: RestApiTransportFailureType.offline,
      DioExceptionType.cancel: RestApiTransportFailureType.cancelled,
    }.entries) {
      final result = await request(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(DioException(requestOptions: options, type: pair.key));
          },
        ),
      );
      expect((result as RestApiTransportFailure).type, pair.value);
    }
  });
}
