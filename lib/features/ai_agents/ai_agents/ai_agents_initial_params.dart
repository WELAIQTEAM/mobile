class AiAgentsInitialParams {
  const AiAgentsInitialParams();

  static AiAgentsInitialParams fromRouteExtra(Object? extra) =>
      extra is AiAgentsInitialParams ? extra : const AiAgentsInitialParams();
}
