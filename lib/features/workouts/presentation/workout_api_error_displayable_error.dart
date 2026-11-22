import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/presentation/displayable_error.dart';

/// Keeps existing generic HTTP messages while errors migrate to operation types.
DisplayableError workoutApiErrorDisplay(ApiError error, String fallback) => DisplayableError.fromCause(
  cause: error,
  message: switch (error.statusCode) {
    404 => 'Тренировка или её элемент не найдены.',
    409 => 'Действие недоступно в текущем состоянии тренировки.',
    422 => 'Проверьте введённые данные и состав тренировки.',
    _ => fallback,
  },
);
