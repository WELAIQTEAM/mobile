import 'package:flutter/widgets.dart';

// Inactive indexed shell branches remain mounted with tickers disabled.
mixin AgentVisibility<W extends StatefulWidget> on State<W>, WidgetsBindingObserver {
  bool _visible = false;
  bool _enabled = false;
  bool _resumed = true;
  void visibilityChanged(bool visible);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _enabled = TickerMode.valuesOf(context).enabled;
    _update();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _update();
  }

  void _update() {
    final visible = _enabled && _resumed;
    if (_visible == visible) return;
    _visible = visible;
    visibilityChanged(visible);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_visible) visibilityChanged(false);
    super.dispose();
  }
}
