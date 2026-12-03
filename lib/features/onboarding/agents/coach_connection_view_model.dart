import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/features/onboarding/agents/agent_session.dart';
import 'package:fitai/features/onboarding/agents/coach_connection_navigator.dart';

abstract class CoachConnectionViewModel<S> extends AppCubit<S> {
  CoachConnectionViewModel(super.initialState, this.session, this.navigator) : _account = session.generation {
    session.addListener(_accountChanged);
  }
  final AgentSession session;
  final CoachConnectionNavigator navigator;
  final int _account;
  bool _visible = false, _finished = false;
  int visibilityGeneration = 0;
  bool get active => _visible && !_finished && !isClosed && session.subject != null && session.generation == _account;

  void _accountChanged() => setVisible(false);
  void setVisible(bool visible) {
    if (_visible == visible) return;
    _visible = visible;
    visibilityGeneration++;
    visibilityChanged();
  }

  void visibilityChanged();

  void finish(void Function() navigate) {
    if (!active) return;
    _finished = true;
    setVisible(false);
    navigate();
  }

  void continueOnboarding() => finish(() => navigator.continueOnboarding(session.subject!));
  void recoverSession() => finish(() {
    session.select(null);
    navigator.signIn();
  });
  void back() => finish(navigator.back);

  @override
  void onClose() {
    session.removeListener(_accountChanged);
    setVisible(false);
  }
}
