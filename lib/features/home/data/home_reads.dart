import 'package:fitai/features/home/data/programs_api.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'dart:async';
import 'package:dartz/dartz.dart';
import 'package:fitai/features/home/domain/model/home_live_workout.dart';

import 'package:fitai/core/data/cached_read.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/domain/model/home_failure.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';

/// The app graph (including its API endpoint) owns one scope. A new login
/// gets new read handles even when the same person signs in again.
class HomeReadSession {
  HomeReadSession(this._create);
  final HomeReads Function() _create;
  String? _subject;
  HomeReads? _reads;
  HomeReads get reads => _reads ??= _create();

  void select(String? subject) {
    if (subject == _subject) return;
    _reads?.close();
    _reads = null;
    _subject = subject;
  }
}

class HomeReads {
  HomeReads(this._loadHome, this._loadHistory, [ProgramsApi? programsApi]) {
    if (programsApi != null) {
      programs = CachedRead(
        key: 'home-programs',
        load: () => programsApi.list(),
        changed: _notify,
        unknown: (_) => const ApiError(type: ApiErrorType.unknown),
      );
    }
  }
  CachedRead<ApiError, List<TrainingProgram>>? programs;
  final LoadHomeUseCase _loadHome;
  final LoadWorkoutHistoryUseCase _loadHistory;
  final _changes = StreamController<void>.broadcast(sync: true);
  Stream<void> get changes => _changes.stream;
  bool get closed => _changes.isClosed;

  // The backend can briefly return an active summary after confirming finish.
  final _finishedIds = <String>{};
  Map<String, Workout> _awaitingHistory = const {};
  Map<String, Workout> get awaitingHistory => _awaitingHistory;
  CachedRead<HomeFailure, HomeContent>? _active;
  CachedRead<HomeFailure, HomeContent>? get active => _active;
  CachedRead<LoadWorkoutHistoryFailure, List<WorkoutHistory>>? history;
  late var _live = _liveRead();
  CachedRead<HomeFailure, Option<HomeLiveWorkout>> get live => _live;

  CachedRead<HomeFailure, Option<HomeLiveWorkout>> _liveRead() => CachedRead(
    key: 'live-workout',
    load: _loadHome.live,
    changed: _notify,
    unknown: (error) => HomeFailure(HomeFailureType.workouts, error),
  );
  HomeLiveWorkout? get liveWorkout {
    final value = live.data?.toNullable();
    return _finishedIds.contains(value?.workout.id) ? null : value;
  }

  DateTime? get day => _day;
  DateTime? _day;
  DateTime? _monday;
  String? _selectedProgramId;
  String? get selectedProgramId => _selectedProgramId;
  String? _activeProgramId;
  DateTime? _activeWeek;
  List<Workout> available = const [];
  HomeFailure? availableFailure;
  int _availableOffset = 0;
  bool _availableEnded = false;
  bool _availableLoaded = false;
  int _pageGeneration = 0;
  Future<void>? _pendingPage;
  bool get canLoadAvailable => _availableLoaded && !_availableEnded && _pendingPage == null && availableFailure == null;

  Future<void> loadMoreAvailable({bool retry = false}) {
    final id = _activeProgramId;
    if (id == null || closed || _availableEnded || (availableFailure != null && !retry)) return Future.value();
    if (_pendingPage case final pending?) return pending;
    final generation = _pageGeneration;
    final offset = _availableOffset;
    final task = _loadPage(id, generation, offset).whenComplete(() {
      if (!closed && generation == _pageGeneration) {
        _pendingPage = null;
        _notify();
      }
    });
    _pendingPage = task;
    return task;
  }

  Future<void> _loadPage(String id, int generation, int offset) async {
    try {
      final result = await _loadHome.availablePage(id, offset);
      if (closed || generation != _pageGeneration) return;
      result.fold((failure) => availableFailure = failure, (rows) {
        final previous = offset == 0 ? const <Workout>[] : available;
        final ids = previous.map((w) => w.id).toSet();
        available = List.unmodifiable([
          ...previous,
          ...rows.where((w) => !_finishedIds.contains(w.id) && ids.add(w.id)),
        ]);
        _availableOffset = offset + rows.length;
        _availableEnded = rows.length < LoadHomeUseCase.availablePageSize;
        _availableLoaded = true;
        availableFailure = null;
      });
    } catch (error) {
      if (!closed && generation == _pageGeneration) availableFailure = HomeFailure(HomeFailureType.workouts, error);
    }
  }

  void _resetAvailable({required bool clear}) {
    _pageGeneration++;
    _pendingPage = null;
    _availableOffset = 0;
    _availableEnded = _availableLoaded = false;
    availableFailure = null;
    if (clear) available = const [];
  }

  Future<void> selectProgram(String id) {
    _selectedProgramId = id;
    return _loadProgramWorkouts();
  }

  Future<void> _loadProgramWorkouts({bool force = false}) async {
    if (closed) return;
    final list = programs?.data;
    if (programs != null && list == null) return;
    final selected =
        list
            ?.where((p) => p.id == _selectedProgramId && (p.status == 'active' || p.status == 'scheduled'))
            .firstOrNull ??
        list?.currentProgram;
    final id = selected?.id;
    final programChanged = _activeProgramId != id;
    if (programChanged || force) _resetAvailable(clear: programChanged);
    final monday = _monday!;
    if (_active == null || programChanged || monday != _activeWeek) {
      _activeWeek = monday;
      _active?.close();
      _activeProgramId = id;
      _active = _activeRead(id, monday);
      _notify();
    }
    await Future.wait([
      _active!.read(force: force),
      if (id != null && !_availableLoaded) loadMoreAvailable(retry: true),
    ]);
  }

  CachedRead<HomeFailure, HomeContent> _activeRead(String? programId, DateTime monday, [HomeContent? seed]) =>
      CachedRead(
        key: ['active-workouts', programId, monday.millisecondsSinceEpoch],
        load: () async => (await _loadHome.execute(programId: programId, weekStart: monday)).map(
          (content) => _finishedIds.isEmpty ? content : _withoutFinished(content),
        ),
        initialData: seed,
        changed: _notify,
        unknown: (error) => HomeFailure(HomeFailureType.workouts, error),
      );

  HomeContent _withoutFinished(HomeContent content) => HomeContent(
    muscleNames: content.muscleNames,
    workouts: List.unmodifiable(content.workouts.where((w) => !_finishedIds.contains(w.id))),
  );

  CachedRead<LoadWorkoutHistoryFailure, List<WorkoutHistory>> _historyRead(
    DateTime monday,
    DateTime day, [
    List<WorkoutHistory>? seed,
  ]) => CachedRead(
    key: ['history', monday.millisecondsSinceEpoch, DateTime(day.year, day.month, day.day + 1).millisecondsSinceEpoch],
    load: () => _loadHistory.execute(fromDate: monday, toDate: day),
    initialData: seed,
    changed: _notify,
    unknown: (_) => const LoadWorkoutHistoryFailure.unknown(ApiError(type: ApiErrorType.unknown)),
  );

  Future<void> load(DateTime now, {bool force = false}) async {
    if (closed) return;
    final day = DateTime(now.year, now.month, now.day);
    final monday = DateTime(day.year, day.month, day.day - day.weekday + 1);
    _monday = monday;
    if (day != _day) {
      history?.close();
      _day = day;
      history = _historyRead(monday, day);
    }
    final refreshActive = force || _needsRefresh;
    final refreshHistory = force || _historyInvalidated;
    _needsRefresh = false;
    _historyInvalidated = false;
    await Future.wait([
      if (programs case final programList?)
        programList.read(force: refreshActive).then((_) => _loadProgramWorkouts(force: refreshActive))
      else
        _loadProgramWorkouts(force: refreshActive),
      live.read(force: refreshActive),
      history!.read(force: refreshHistory),
    ]);
  }

  void finished(Workout workout, {DateTime? now}) {
    if (closed) return;
    _finishedIds.add(workout.id);
    _live.close();
    _live = _liveRead();
    _awaitingHistory = Map.unmodifiable({..._awaitingHistory, workout.id: workout});
    final day = _day;
    final monday = _monday;
    if (monday != null) {
      final data = _active?.data;
      _active?.close();
      _active = _activeRead(_activeProgramId, monday, data == null ? null : _withoutFinished(data));
    }
    final start = workout.startedAt?.toLocal();
    if (day != null &&
        monday != null &&
        (start == null || (!start.isBefore(monday) && start.isBefore(DateTime(day.year, day.month, day.day + 1))))) {
      final previous = history?.data;
      history?.close();
      history = _historyRead(monday, day, previous);
      _historyInvalidated = true;
    }
    _needsRefresh = true;
    unawaited(load(now ?? DateTime.now()));
    _notify();
  }

  bool _needsRefresh = false;
  bool _historyInvalidated = false;

  void _notify() {
    if (closed) return;
    final records = history?.data;
    if (_awaitingHistory.isNotEmpty && records != null) {
      final acknowledged = records.map((record) => record.id).where(_awaitingHistory.containsKey);
      if (acknowledged.isNotEmpty) {
        final pending = Map.of(_awaitingHistory);
        for (final id in acknowledged) {
          pending.remove(id);
        }
        _awaitingHistory = Map.unmodifiable(pending);
      }
    }
    _changes.add(null);
  }

  void close() {
    _active?.close();
    history?.close();
    programs?.close();
    live.close();
    _changes.close();
  }
}
