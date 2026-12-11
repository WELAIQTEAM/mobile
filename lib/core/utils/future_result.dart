import 'package:equatable/equatable.dart';

import 'package:fitai/core/presentation/displayable_error.dart';

class FutureResult<T> extends Equatable {
  const FutureResult(this.result, this.status, this.error);

  const FutureResult.empty() : result = null, status = FutureStatus.notStarted, error = null;

  const FutureResult.pending() : result = null, status = FutureStatus.pending, error = null;

  const FutureResult.success(this.result) : status = FutureStatus.fulfilled, error = null;

  const FutureResult.rejected(this.error) : result = null, status = FutureStatus.rejected;

  final T? result;
  final FutureStatus status;
  final DisplayableError? error;

  bool get isNotStarted => status == FutureStatus.notStarted;
  bool get isPending => status == FutureStatus.pending;
  bool get isFulfilled => status == FutureStatus.fulfilled;
  bool get isRejected => status == FutureStatus.rejected;

  FutureResult<R> mapResult<R>(R? Function(T?) mapper) => FutureResult<R>(mapper(result), status, error);

  FutureResult<void> get statusOnly => FutureResult<void>(null, status, error);

  FutureResult<T> copyWith({
    T? result,
    FutureStatus? status,
    DisplayableError? error,
  }) => FutureResult<T>(
    result ?? this.result,
    status ?? this.status,
    error ?? this.error,
  );

  @override
  List<Object?> get props => [result, status, error];
}

enum FutureStatus { notStarted, pending, fulfilled, rejected }
