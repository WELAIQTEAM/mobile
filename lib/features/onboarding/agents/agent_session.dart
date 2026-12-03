import 'package:flutter/foundation.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/onboarding/domain/model/connected_agent.dart';
import 'package:fitai/features/onboarding/domain/use_cases/load_connected_agents_use_case.dart';

/// The auth graph selects this session on sign-in, launch and sign-out.
class AgentSession extends ChangeNotifier {
  AgentSession(this._loadConnectedAgentsUseCase);
  final LoadConnectedAgentsUseCase _loadConnectedAgentsUseCase;
  String? _subject;
  int _generation = 0;
  String? get subject => _subject;
  int get generation => _generation;
  Map<String, ConnectedAgent>? _agents;
  bool hasProvider(String provider) => _agents?.values.any((agent) => agent.provider == provider) ?? false;

  void select(String? subject) {
    if (subject == _subject) return;
    _subject = subject;
    _generation++;
    _agents = null;
    notifyListeners();
  }

  // Serialize across both routes, including a resume while an older GET is draining.
  Future<void>? _tail;
  Future<ConnectedAgentsResult?> refresh(bool Function() stillVisible) {
    final generation = _generation;
    bool current() => _subject != null && generation == _generation && stillVisible();
    final next = (_tail ?? Future<void>.value()).then((_) async {
      if (!current()) return null;
      final result = await _loadConnectedAgentsUseCase.execute();
      if (!current()) return null;
      result.doOn(success: (agents) => _agents = agents);
      return result;
    });
    _tail = next.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return next;
  }
}
