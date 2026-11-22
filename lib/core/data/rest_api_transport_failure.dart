/// Failures that do not contain an HTTP response from the application API.
enum RestApiTransportFailureType { timeout, offline, cancelled, responseParsing, unknown }

class RestApiTransportFailure {
  const RestApiTransportFailure(this.type);

  final RestApiTransportFailureType type;
}
