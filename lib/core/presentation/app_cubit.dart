import 'dart:async';

import 'package:flutter/foundation.dart' show nonVirtual;
import 'package:flutter_bloc/flutter_bloc.dart';

/// Cubit base class used by feature ViewModels.
abstract class AppCubit<S> extends Cubit<S> {
  AppCubit(super.initialState);

  var _isInitialized = false;

  void safeEmit(S next) {
    if (!isClosed) emit(next);
  }

  /// Guards the receiver of a call, e.g. `safeCall(navigator)?.close()`.
  T? safeCall<T>(T receiver) => isClosed ? null : receiver;

  void onInit() {}

  FutureOr<void> onClose() {}

  void initialize() {
    if (_isInitialized) return;
    _isInitialized = true;
    onInit();
  }

  @override
  @nonVirtual
  Future<void> close() async {
    try {
      await onClose();
    } finally {
      await super.close();
    }
  }
}
