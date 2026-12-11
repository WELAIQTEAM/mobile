import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fitai/core/logging/app_logger.dart';

class DebugHttpInterceptor extends Interceptor {
  const DebugHttpInterceptor(this._logger);

  final AppLogger _logger;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.debug('HTTP request: ${options.method} ${_url(options)}');
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _logResponse(response);
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final response = err.response;
    if (response != null) {
      _logResponse(response);
    } else {
      _logger.debug('HTTP error: ${err.requestOptions.method} ${_url(err.requestOptions)} — ${err.type.name}');
    }
    handler.next(err);
  }

  void _logResponse(Response response) {
    final options = response.requestOptions;
    final body = _body(response.data);
    _logger.debug('HTTP response ${response.statusCode ?? 'unknown'}: ${options.method} ${_url(options)}\n$body');
  }

  static Uri _url(RequestOptions options) {
    final uri = options.uri;
    return Uri(scheme: uri.scheme, host: uri.host, port: uri.hasPort ? uri.port : null, path: uri.path);
  }

  static String _body(Object? data) {
    if (data == null) return '(empty body)';
    if (data is Uint8List || data is ResponseBody) return '(binary body)';
    if (data is String) {
      try {
        data = jsonDecode(data);
      } on FormatException {
        return '(non-JSON response)';
      }
    }
    const limit = 8192;
    final json = jsonEncode(_redact(data));
    return json.length > limit ? '${json.substring(0, limit)}…' : json;
  }

  static final _sensitive = RegExp(r'token|password|secret|authorization|cookie|api[_-]?key', caseSensitive: false);
  static final _credential = RegExp(r'Bearer\s+[^\s"]+|\beyJ[\w-]*\.[\w-]+\.[\w-]+', caseSensitive: false);

  static Object? _redact(Object? value) {
    if (value is Map) {
      return {
        for (final entry in value.entries)
          entry.key.toString(): _sensitive.hasMatch(entry.key.toString()) ? '[redacted]' : _redact(entry.value),
      };
    }
    if (value is List) return value.map(_redact).toList();
    if (value is String) return value.replaceAll(_credential, '[redacted]');
    return value;
  }
}
