import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/workouts/data/models/workout_start_body.dart';
import 'package:fitai/features/workouts/domain/model/failures/start_workout_failure.dart';
import 'package:fitai/features/workouts/domain/model/workout_start_request.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_start_queue.dart';

/// At most one unresolved start per signed-in account and API endpoint.
class PendingWorkoutStarts implements WorkoutStartQueue {
  PendingWorkoutStarts(this.endpoint, {this.directory = getApplicationSupportDirectory});
  final String endpoint;
  final Future<Directory> Function() directory;
  String? _subject;
  final _inFlight = <String, Future<StartResult?>>{};

  void select(String? subject) => _subject = subject;

  @override
  Future<StartResult?> deliver(
    WorkoutStartRequest? next,
    Future<StartResult> Function(WorkoutStartRequest) send,
  ) async {
    final subject = _subject;
    if (subject == null) return left(const StartWorkoutFailure.unknown(ApiError(type: ApiErrorType.cancelled)));
    final active = _inFlight[subject];
    if (active != null) {
      final result = await active;
      if (result != null || next == null) return result;
      if (_subject != subject) return left(const StartWorkoutFailure.unknown(ApiError(type: ApiErrorType.cancelled)));
      return deliver(next, send);
    }
    final operation = _deliver(subject, next, send);
    _inFlight[subject] = operation;
    try {
      return await operation;
    } finally {
      _inFlight.remove(subject);
    }
  }

  Future<StartResult?> _deliver(
    String subject,
    WorkoutStartRequest? next,
    Future<StartResult> Function(WorkoutStartRequest) send,
  ) async {
    try {
      final scope = base64Url.encode(utf8.encode(jsonEncode([endpoint, subject])));
      final dir = await directory();
      final file = File('${dir.path}/workout-start-$scope.json');
      WorkoutStartRequest request;
      if (await file.exists()) {
        final saved = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
        request = WorkoutStartBody.restore(saved['key'] as String, saved['body'] as Map<String, dynamic>);
        // A changed template scope is a new user intent, never replay it with the old key.
        if (next != null &&
            request.templateId == next.templateId &&
            (!setEquals(request.futureRows, next.futureRows) || !mapEquals(request.replacements, next.replacements))) {
          request = next;
        }
      } else {
        if (next == null) return null;
        request = next;
      }
      if (identical(request, next)) {
        final temp = File('${file.path}.tmp');
        await temp.writeAsString(
          jsonEncode({'key': request.key, 'body': WorkoutStartBody(request).toJson()}),
          flush: true,
        );
        await temp.rename(file.path);
      }
      if (_subject != subject) return left(const StartWorkoutFailure.unknown(ApiError(type: ApiErrorType.cancelled)));
      var result = await send(request);
      if (result.fold((failure) => failure.error.type == ApiErrorType.timeout, (_) => false) && _subject == subject) {
        result = await send(request);
      }
      if (result.fold((failure) => !failure.keepPending, (_) => true)) await file.delete();
      return result;
    } catch (_) {
      return left(const StartWorkoutFailure.unknown(ApiError(type: ApiErrorType.unknown)));
    }
  }
}
