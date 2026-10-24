import 'package:equatable/equatable.dart';

/// A safe message that can be rendered by a screen without exposing raw errors.
class DisplayableError extends Equatable implements Exception {
  const DisplayableError({required this.message, this.title = ''});

  final String title;
  final String message;

  @override
  List<Object?> get props => [title, message];
}

abstract interface class HasDisplayableError {
  DisplayableError displayableError();
}
