import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/future_result.dart';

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
