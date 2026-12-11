import 'dart:io' show HttpDate, HttpException;

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import 'package:fitai/core/data/api_services.dart';
import 'package:fitai/core/data/jsonable.dart';
import 'package:fitai/core/data/rest_api_error_response.dart';
import 'package:fitai/core/data/rest_api_transport_failure.dart';
import 'package:fitai/core/utils/either_extensions.dart';

typedef MappingFunc<R> = R Function(dynamic);
typedef ErrorMappingFunc<E> = E Function(dynamic);
typedef HttpErrorMappingFunc<E> = E Function(RestApiErrorResponse);

class DioService {
  DioService({required Dio client, List<Interceptor> interceptors = const []}) : _dio = client {
    _dio.interceptors.addAll(interceptors);
  }

  final Dio _dio;
  DateTime? _serverTime;
  final _sinceServerTime = Stopwatch();

  DateTime serverNow() => _serverTime?.add(_sinceServerTime.elapsed) ?? DateTime.now();

  void _observeServerTime(Headers headers) {
    final date = headers['date']?.firstOrNull;
    if (date == null) return;
    try {
      final time = HttpDate.parse(date);
      if (_serverTime != null && !time.isAfter(serverNow())) return;
      _serverTime = time;
      _sinceServerTime
        ..reset()
        ..start();
    } on HttpException {
      // A malformed optional Date header must not affect the API result.
    }
  }

  Future<Either<E, R>> get<E, R>({
    required ApiServices services,
    required String method,
    required MappingFunc<R> mappingFunc,
    required ErrorMappingFunc<E> errorMappingFunc,
    required HttpErrorMappingFunc<E> httpErrorMappingFunc,
    CancelToken? cancelToken,
    Jsonable? query,
    Jsonable? data,
  }) => _request(
    services: services,
    method: method,
    query: query,
    data: data,
    mappingFunc: mappingFunc,
    errorMappingFunc: errorMappingFunc,
    httpErrorMappingFunc: httpErrorMappingFunc,
    options: Options(method: 'GET'),
    cancelToken: cancelToken,
  );

  Future<Either<E, R>> post<E, R>({
    required ApiServices services,
    required String method,
    required MappingFunc<R> mappingFunc,
    required ErrorMappingFunc<E> errorMappingFunc,
    required HttpErrorMappingFunc<E> httpErrorMappingFunc,
    Jsonable? query,
    Jsonable? data,
    Options? options,
  }) => _request(
    services: services,
    method: method,
    query: query,
    data: data,
    mappingFunc: mappingFunc,
    errorMappingFunc: errorMappingFunc,
    httpErrorMappingFunc: httpErrorMappingFunc,
    options: _withMethod('POST', options),
  );

  Future<Either<E, R>> patch<E, R>({
    required ApiServices services,
    required String method,
    required MappingFunc<R> mappingFunc,
    required ErrorMappingFunc<E> errorMappingFunc,
    required HttpErrorMappingFunc<E> httpErrorMappingFunc,
    Jsonable? data,
  }) => _request(
    services: services,
    method: method,
    data: data,
    mappingFunc: mappingFunc,
    errorMappingFunc: errorMappingFunc,
    httpErrorMappingFunc: httpErrorMappingFunc,
    options: Options(method: 'PATCH'),
  );

  Future<Either<E, R>> put<E, R>({
    required ApiServices services,
    required String method,
    required MappingFunc<R> mappingFunc,
    required ErrorMappingFunc<E> errorMappingFunc,
    required HttpErrorMappingFunc<E> httpErrorMappingFunc,
    Jsonable? data,
  }) => _request(
    services: services,
    method: method,
    data: data,
    mappingFunc: mappingFunc,
    errorMappingFunc: errorMappingFunc,
    httpErrorMappingFunc: httpErrorMappingFunc,
    options: Options(method: 'PUT'),
  );

  Future<Either<E, R>> delete<E, R>({
    required ApiServices services,
    required String method,
    required MappingFunc<R> mappingFunc,
    required ErrorMappingFunc<E> errorMappingFunc,
    required HttpErrorMappingFunc<E> httpErrorMappingFunc,
    Jsonable? data,
  }) => _request(
    services: services,
    method: method,
    data: data,
    mappingFunc: mappingFunc,
    errorMappingFunc: errorMappingFunc,
    httpErrorMappingFunc: httpErrorMappingFunc,
    options: Options(method: 'DELETE'),
  );

  Future<Either<E, Unit>> download<E>({
    required ApiServices services,
    required String method,
    required String savePath,
    required ErrorMappingFunc<E> errorMappingFunc,
    required HttpErrorMappingFunc<E> httpErrorMappingFunc,
    Jsonable? query,
    Jsonable? data,
  }) async {
    try {
      final response = await _dio.download(
        '${services.endpoint}$method',
        savePath,
        data: data?.toJson(),
        queryParameters: query?.toJson(),
      );
      if (_isSuccess(response.statusCode)) return success(unit);
      return failure(
        httpErrorMappingFunc(
          RestApiErrorResponse.fromData(
            response.data,
            statusCode: response.statusCode,
          ),
        ),
      );
    } on DioException catch (error) {
      return _dioFailure(error, errorMappingFunc, httpErrorMappingFunc);
    } catch (error) {
      return failure(errorMappingFunc(error));
    }
  }

  Future<Either<E, R>> _request<E, R>({
    required ApiServices services,
    required String method,
    required MappingFunc<R> mappingFunc,
    required ErrorMappingFunc<E> errorMappingFunc,
    required HttpErrorMappingFunc<E> httpErrorMappingFunc,
    required Options options,
    CancelToken? cancelToken,
    Jsonable? query,
    Jsonable? data,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        '${services.endpoint}$method',
        data: data?.toJson(),
        queryParameters: query?.toJson(),
        options: options,
        cancelToken: cancelToken,
      );
      _observeServerTime(response.headers);
      if (_isSuccess(response.statusCode)) {
        try {
          return success(mappingFunc(response.data));
        } catch (_) {
          return failure(errorMappingFunc(const RestApiTransportFailure(RestApiTransportFailureType.responseParsing)));
        }
      }
      return failure(
        httpErrorMappingFunc(
          RestApiErrorResponse.fromData(
            response.data,
            statusCode: response.statusCode,
          ),
        ),
      );
    } on DioException catch (error) {
      return _dioFailure(error, errorMappingFunc, httpErrorMappingFunc);
    } catch (error) {
      return failure(errorMappingFunc(error));
    }
  }

  Either<E, R> _dioFailure<E, R>(
    DioException error,
    ErrorMappingFunc<E> errorMappingFunc,
    HttpErrorMappingFunc<E> httpErrorMappingFunc,
  ) {
    final response = error.response;
    if (response != null) {
      return failure(
        httpErrorMappingFunc(
          RestApiErrorResponse.fromData(
            response.data,
            statusCode: response.statusCode,
          ),
        ),
      );
    }
    final type = switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => RestApiTransportFailureType.timeout,
      DioExceptionType.connectionError => RestApiTransportFailureType.offline,
      DioExceptionType.cancel => RestApiTransportFailureType.cancelled,
      _ => RestApiTransportFailureType.unknown,
    };
    return failure(errorMappingFunc(RestApiTransportFailure(type)));
  }

  bool _isSuccess(int? statusCode) => statusCode != null && statusCode >= 200 && statusCode < 300;

  Options _withMethod(String method, Options? options) => (options ?? Options())..method = method;
}
