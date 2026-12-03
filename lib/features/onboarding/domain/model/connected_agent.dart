class ConnectedAgent {
  const ConnectedAgent({required this.clientId, required this.provider, required this.lastSeenAt});
  final String clientId, provider;
  final DateTime lastSeenAt;
}
