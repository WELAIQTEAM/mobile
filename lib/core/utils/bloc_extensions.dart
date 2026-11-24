import 'dart:async';

import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/core/utils/future_result.dart';
import 'package:fitai/core/utils/stream_result.dart';
import 'package:dartz/dartz.dart';

extension AsObservableFuture<T> on Future<T> {
  Future<T> observeStatusChanges(void Function(FutureResult<T>) onChange) {
    onChange(
      //ignore: prefer-trailing-comma
      const FutureResult(null, FutureStatus.pending, null),
    );

    return then((value) {
      onChange(
        //ignore: prefer-trailing-comma
        FutureResult(value, FutureStatus.fulfilled, null),
      );

      return value;
    }).catchError((error) {
      onChange(
        //ignore: prefer-trailing-comma
        FutureResult(
          null,
          FutureStatus.rejected,
          error is DisplayableError
              ? error
              : const DisplayableError(
                  message: 'Не удалось выполнить действие.',
                ),
        ),
      );

      throw error as Object;
    });
  }
}

extension AsObservableStream<T> on Stream<T> {
  void observeStatusChanges({
    void Function(StreamResult<T>)? onStatusChange,
    void Function(T)? onEmit,
    required void Function(StreamSubscription<T>) onSubscribed,
  }) {
    // subscription should be handled in `onSubscribed` and properly disposed on call site.
    //ignore: cancel_subscriptions
    final subscription = listen(
      (value) {
        onStatusChange?.call(
          //ignore: prefer-trailing-comma
          StreamResult(value, StreamStatus.emission, null),
        );
        onEmit?.call(value);
      },
      onError: (error) {
        onStatusChange?.call(
          //ignore: prefer-trailing-comma
          StreamResult(null, StreamStatus.rejected, error),
        );

        throw error as Object;
      },
      onDone: () {
        onStatusChange?.call(
          //ignore: prefer-trailing-comma
          const StreamResult(null, StreamStatus.finished, null),
        );
      },
    );
    onSubscribed(subscription);
    onStatusChange?.call(
      //ignore: prefer-trailing-comma
      const StreamResult(null, StreamStatus.pendingFirstEmission, null),
    );
  }
}

extension EitherResultExtensions<L, R> on FutureResult<Either<L, R>> {
  R? getSuccess() => result?.getSuccess();

  L? getFailure() => result?.getFailure();

  FutureResult<Either<L, R2>> mapSuccess<R2>(R2 Function(R) mapper) => //
      mapResult((result) => result?.map(mapper));
}
