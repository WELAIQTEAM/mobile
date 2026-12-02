import 'dart:async';

import 'package:cached_query/cached_query.dart';
import 'package:dartz/dartz.dart';

/// One bounded, in-memory resource. Its owner replaces the handle on a write
/// or a session change, so a previous request cannot publish to the new query.
class CachedRead<F extends Object, T extends Object> {
  CachedRead({
    required Object key,
    required Future<Either<F, T>> Function() load,
    required this.changed,
    required this.unknown,
    T? initialData,
  }) : _query = Query<T>(
         key: key,
         cache: CachedQuery.asNewInstance(),
         config: QueryConfig<T>(staleDuration: const Duration(seconds: 30), ignoreCacheDuration: true),
         initialData: initialData,
         queryFn: () async => (await load()).fold((failure) => throw failure, (value) => value),
       );

  final Query<T> _query;
  final void Function() changed;
  final F Function(Object error) unknown;
  bool _closed = false;
  Future<void>? _pending;
  F? failure;
  T? get data => _query.state.data;

  /// Joins an existing request or returns a fresh snapshot without starting a request.
  Future<T?> available() async {
    await _pending;
    return !_closed && failure == null && !_query.stale ? data : null;
  }

  Future<void> read({bool force = false}) => _pending ??= _read(force).whenComplete(() {
    _pending = null;
  });

  Future<void> _read(bool force) async {
    if (force || failure != null) await _query.invalidate(refetchActive: false);
    if (_closed) return;
    final result = await _query.fetch();
    if (_closed) return;
    final error = result.error;
    failure = error == null
        ? null
        : error is F
        ? error
        : unknown(error as Object);
    changed();
  }

  void close() {
    _closed = true;
    unawaited(_query.dispose());
  }
}
