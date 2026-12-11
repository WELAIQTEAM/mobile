enum CoachAssistant {
  chatGpt('chatgpt', 'ChatGPT'),
  claude('claude', 'Claude'),
  gemini('gemini', 'Gemini'),
  other('other', 'Another AI agent');

  const CoachAssistant(this.provider, this.label);
  final String provider;
  final String label;
}
