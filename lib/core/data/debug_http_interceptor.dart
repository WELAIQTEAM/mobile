import 'package:dio/dio.dart';
import 'package:talker/talker.dart';

/// Logs one line per completed request without headers, bodies, or query values.
class DebugHttpInterceptor extends Interceptor {
  const DebugHttpInterceptor(this._talker);

  final Talker _talker;

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _log(response.requestOptions, '${response.statusCode ?? 'noStatusCode'}');
    handler.next(response);
  }

  @override
  void onError(DioException error, ErrorInterceptorHandler handler) {
    final statusCode = error.response?.statusCode;
    final outcome = statusCode?.toString() ??
        (error.error?.runtimeType.toString() ?? error.type.name);
    _log(error.requestOptions, outcome);
    handler.next(error);
  }

  void _log(RequestOptions options, String outcome) {
    final uri = options.uri;
    final url = Uri(
      scheme: uri.scheme,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: uri.path,
    );
    _talker.debug('${options.method} - $url - $outcome');
  }
}
