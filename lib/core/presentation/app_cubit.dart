import 'package:flutter_bloc/flutter_bloc.dart';

/// Cubit base class used by feature ViewModels.
abstract class AppCubit<S> extends Cubit<S> {
  AppCubit(super.initialState);

  var _isInitialized = false;

  void onInit() {}

  void onClose() {}

  void initialize() {
    if (_isInitialized) return;
    _isInitialized = true;
    onInit();
  }

  @override
  Future<void> close() {
    onClose();
    return super.close();
  }
}
