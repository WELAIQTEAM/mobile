enum CoachAssistant {
  chatGpt('chatgpt', 'ChatGPT', 'Most popular'),
  claude('claude', 'Claude', 'By Anthropic'),
  gemini('gemini', 'Gemini', 'By Google'),
  other('other', 'Another AI agent', 'Any assistant that supports MCP');

  const CoachAssistant(this.provider, this.label, this.description);
  final String provider;
  final String label;
  final String description;
}

class CoachSelectionInitialParams {
  const CoachSelectionInitialParams({this.assistant = CoachAssistant.chatGpt});
  final CoachAssistant assistant;

  static CoachSelectionInitialParams fromRouteExtra(Object? extra) =>
      extra is CoachSelectionInitialParams ? extra : const CoachSelectionInitialParams();
}
