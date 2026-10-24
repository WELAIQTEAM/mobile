import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/core/presentation/app_cubit.dart';

mixin HasViewModel<P> on StatefulWidget {
  P get viewModel;
}

mixin HasInitialParams on StatefulWidget {
  Object? get initialParams;
}

typedef SubscriptionListerWhen<C> = bool Function(C previous, C current);

mixin ViewModelStateMixinAuto<
  S,
  VM extends AppCubit<S>,
  W extends HasInitialParams
>
    on State<W> {
  late final VM viewModel = getIt<VM>(param1: widget.initialParams);

  S get state => viewModel.state;

  bool disposeViewModel = true;

  Widget stateObserver({
    required BlocWidgetBuilder<S> builder,
    BlocBuilderCondition<S>? buildWhen,
  }) => BlocBuilder<VM, S>(
    bloc: viewModel,
    buildWhen: buildWhen,
    builder: builder,
  );

  Widget stateListener({
    required BlocWidgetListener<S> listener,
    BlocListenerCondition<S>? listenWhen,
    Widget? child,
  }) => BlocListener<VM, S>(
    bloc: viewModel,
    listener: listener,
    listenWhen: listenWhen,
    child: child,
  );

  Widget stateConsumer({
    required BlocWidgetListener<S> listener,
    required BlocWidgetBuilder<S> builder,
    BlocListenerCondition<S>? listenWhen,
    BlocBuilderCondition<S>? buildWhen,
  }) => BlocConsumer<VM, S>(
    bloc: viewModel,
    listener: listener,
    listenWhen: listenWhen,
    buildWhen: buildWhen,
    builder: builder,
  );

  @override
  void initState() {
    super.initState();
    viewModel.initialize();
  }

  @override
  void dispose() {
    if (disposeViewModel) viewModel.close();
    super.dispose();
  }
}

mixin SubscriptionsMixin<S> on AppCubit<S> {
  final _subscriptions = <StreamSubscription<dynamic>>[];

  void operator <<(StreamSubscription<dynamic> subscription) =>
      _subscriptions.add(subscription);

  @override
  Future<void> close() async {
    final subscriptions = List<StreamSubscription<dynamic>>.of(_subscriptions);
    _subscriptions.clear();
    try {
      await Future.wait(
        subscriptions.map((subscription) => subscription.cancel()),
      );
    } finally {
      await super.close();
    }
  }
}
