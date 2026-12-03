import 'package:flutter/material.dart';

class CoachRouteObserver extends NavigatorObserver with ChangeNotifier {
  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) => notifyListeners();
}

final coachRouteObserver = CoachRouteObserver();

mixin CoachVisibility<W extends StatefulWidget> on State<W> implements WidgetsBindingObserver {
  Route<dynamic>? _route;
  bool _resumed =
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed ||
      WidgetsBinding.instance.lifecycleState == null;

  void setCoachVisible(bool visible);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    coachRouteObserver.addListener(_updateVisibility);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    _updateVisibility();
  }

  void _updateVisibility() => setCoachVisible(_resumed && (_route?.isCurrent ?? false));

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _updateVisibility();
  }

  @override
  void dispose() {
    coachRouteObserver.removeListener(_updateVisibility);
    WidgetsBinding.instance.removeObserver(this);
    setCoachVisible(false);
    super.dispose();
  }
}
