import 'dart:async';

import 'package:dartz/dartz.dart';

import 'package:fitai/core/data/cached_read.dart';
import 'package:fitai/core/domain/model/api_error.dart';
import 'package:fitai/core/utils/either_extensions.dart';
import 'package:fitai/features/home/domain/model/failures/check_active_program_failure.dart';
import 'package:fitai/features/home/domain/model/failures/list_programs_failure.dart';
import 'package:fitai/features/home/domain/model/failures/load_home_failure.dart';
import 'package:fitai/features/home/domain/model/home_content.dart';
import 'package:fitai/features/home/domain/model/home_live_workout.dart';
import 'package:fitai/features/home/domain/model/training_program.dart';
import 'package:fitai/features/home/domain/repositories/program_repository.dart';
import 'package:fitai/features/home/domain/use_cases/load_home_use_case.dart';
import 'package:fitai/features/journal/domain/model/failures/load_workout_history_failure.dart';
import 'package:fitai/features/journal/domain/model/workout_history.dart';
import 'package:fitai/features/journal/domain/use_cases/load_workout_history_use_case.dart';
import 'package:fitai/features/workouts/domain/model/workout.dart';
import 'package:fitai/features/workouts/domain/model/workout_template.dart';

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
  HomeReads(this._loadHome, this._loadHistory, [this._programRepository]) {
    if (_programRepository != null) programs = _programRead();
  }

  final ProgramRepository? _programRepository;
  CachedRead<ListProgramsFailure, List<TrainingProgram>> _programRead([List<TrainingProgram>? saved]) => CachedRead(
    key: 'home-programs',
    initialData: saved,
    load: () => _programRepository!.list(),
    changed: _notify,
    unknown: (_) => const ListProgramsFailure.unknown(ApiError(type: ApiErrorType.unknown)),
  );
  CachedRead<ListProgramsFailure, List<TrainingProgram>>? programs;
  Future<Either<CheckActiveProgramFailure, bool>> hasActiveProgramWithWorkouts() async {
    final list = programs;
    if (list == null) return left(const CheckActiveProgramFailure.unknown(ApiError(type: ApiErrorType.unknown)));
    await list.read(force: true);
    if (closed) return left(const CheckActiveProgramFailure.unknown(ApiError(type: ApiErrorType.cancelled)));
    if (list.failure case final error?) return left(CheckActiveProgramFailure.unknown(error.error));
    final data = list.data;
    if (data == null) {
      return left(const CheckActiveProgramFailure.unknown(ApiError(type: ApiErrorType.invalidResponse)));
    }
    final activePrograms = data.where((program) => program.status == 'active');
    if (activePrograms.any((program) => program.counts.total > 0 || program.templateIds.isNotEmpty)) return right(true);

    // A program can already have workout templates before its schedule is set.
    ApiError? previewError;
    final date = DateTime.now().toUtc();
    for (final program in activePrograms) {
      final result = await _programRepository!.preview(program.id, date);
      if (closed) return left(const CheckActiveProgramFailure.unknown(ApiError(type: ApiErrorType.cancelled)));
      if (result.getSuccess()?.templates.isNotEmpty == true) return right(true);
      previewError ??= result.getFailure()?.error;
    }
    return previewError == null ? right(false) : left(CheckActiveProgramFailure.unknown(previewError));
  }

  final LoadHomeUseCase _loadHome;
  final LoadWorkoutHistoryUseCase _loadHistory;
  final _changes = StreamController<void>.broadcast(sync: true);
  Stream<void> get changes => _changes.stream;
  bool get closed => _changes.isClosed;

  // The backend can briefly return an active summary after confirming finish.
  final _finishedIds = <String>{};
  Map<String, Workout> _awaitingHistory = const {};
  Map<String, Workout> get awaitingHistory => _awaitingHistory;
  CachedRead<LoadHomeFailure, HomeContent>? _active;
  CachedRead<LoadHomeFailure, HomeContent>? get active => _active;
  CachedRead<LoadWorkoutHistoryFailure, List<WorkoutHistory>>? history;
  late var _live = _liveRead();
  CachedRead<LoadHomeFailure, Option<HomeLiveWorkout>> get live => _live;

  CachedRead<LoadHomeFailure, Option<HomeLiveWorkout>> _liveRead([HomeLiveWorkout? started]) => CachedRead(
    key: 'live-workout',
    initialData: started == null ? null : some(started),
    load: _loadHome.live,
    changed: _notify,
    unknown: (_) => const LoadHomeFailure.unknown(ApiError(type: ApiErrorType.unknown)),
  );
  HomeLiveWorkout? get liveWorkout {
    final value = live.data?.toNullable();
    return _finishedIds.contains(value?.workout.id) ? null : value;
  }

  DateTime? get day => _day;
  DateTime? _day;
  DateTime? _monday;
  String? _selectedProgramId;
  String? _displayProgramId;
  DateTime? _displayDate;
  String? get selectedProgramId => _displayProgramId;
  int templateRevision = 0;
  DateTime? _selectedDate;
  DateTime? get selectedDate => _displayDate ?? _day;
  final _previews = <(String?, DateTime), CachedRead<LoadHomeFailure, HomeContent>>{};

  // A newly created program may not be in the cached Workout list yet.
  Future<void> openProgram(TrainingProgram selected) async {
    final current = programs;
    if (closed || current == null) return;
    final items = current.data ?? const <TrainingProgram>[];
    if (!items.any((p) => p.id == selected.id)) {
      programs = _programRead(List.unmodifiable([...items, selected]));
      current.close();
    }
    await selectProgram(selected.id);
  }

  Future<void> selectProgram(String id) {
    _selectedProgramId = id;
    return _loadProgramWorkouts();
  }

  Future<void> selectDate(DateTime date) {
    _selectedDate = date;
    return _loadProgramWorkouts();
  }

  TrainingProgram? get program =>
      programs?.data?.where((program) => program.isOpen).selectedOrCurrent(_selectedProgramId);

  CachedRead<LoadHomeFailure, HomeContent> _preview(String? programId, DateTime day) => _previews.putIfAbsent(
    (programId, day),
    () => CachedRead(
      key: ['templates', programId, day.toIso8601String()],
      load: () => _loadHome.execute(programId: programId, date: day),
      changed: _notify,
      unknown: (_) => const LoadHomeFailure.unknown(ApiError(type: ApiErrorType.unknown)),
    ),
  );

  Future<void> _loadProgramWorkouts({bool force = false}) async {
    if (closed || (programs != null && programs!.data == null)) return;
    final day = _selectedDate ?? _day ?? DateTime.now();
    final id = program?.id;
    final read = _preview(id, day);
    await read.read(force: force);
    if (!closed && (_selectedDate ?? _day) == day && program?.id == id && identical(read, _previews[(id, day)])) {
      _displayProgramId = id;
      _displayDate = day;
      _active = read;
      _notify();
    }
  }

  Future<Either<LoadHomeFailure, WorkoutTemplate>> templateFor(
    String programId,
    String templateId,
    DateTime day, {
    bool force = false,
  }) async {
    if (closed) return left(const LoadHomeFailure.workouts(ApiError(type: ApiErrorType.cancelled)));
    final read = _preview(programId, DateTime(day.year, day.month, day.day));
    await read.read(force: force);
    if (closed) return left(const LoadHomeFailure.workouts(ApiError(type: ApiErrorType.cancelled)));
    final template = read.data?.templates.where((t) => t.id == templateId).firstOrNull;
    if (read.failure case final failure?) return left(failure);
    return template == null
        ? left(const LoadHomeFailure.unknown(ApiError(type: ApiErrorType.unknown)))
        : right(template);
  }

  Future<Either<LoadHomeFailure, HomeContent>> loadMonth(DateTime month) async {
    if (programs == null || closed) return right(const HomeContent(workouts: []));
    if (programs!.data == null) await programs!.read();
    if (programs!.failure case final error?) return left(LoadHomeFailure.workouts(error.error));
    if (program == null) return right(const HomeContent(workouts: []));
    if (_day == null) await load(DateTime.now());
    if (_active == null || !identical(_active, _previews[(program?.id, _selectedDate)])) {
      await _loadProgramWorkouts();
    }
    final selected = program;
    final content = _active?.data;
    if (_active?.failure case final failure?) return left(failure);
    if (selected == null || content == null) return right(const HomeContent(workouts: []));
    final templates = {for (final t in content.templates) t.id: t};
    final plans = <Workout>[];
    for (var i = 1; i <= DateTime(month.year, month.month + 1, 0).day; i++) {
      final date = DateTime(month.year, month.month, i);
      final t = templates[selected.templateOn(date, previewWeekStart: _monday)];
      if (t != null) plans.add(t.forDisplay(day: date));
    }
    return right(HomeContent(workouts: plans, muscleNames: content.muscleNames));
  }

  void invalidateTemplates(String? programId) {
    templateRevision++;
    _previews.removeWhere((key, read) {
      if (key.$1 != programId) return false;
      read.close();
      return true;
    });
  }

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

  Future<void> load(DateTime now, {bool force = false, bool refreshLive = false}) async {
    if (closed) return;
    final utc = now.toUtc();
    final day = DateTime(utc.year, utc.month, utc.day);
    final monday = DateTime(day.year, day.month, day.day - day.weekday + 1);
    _monday = monday;
    if (day != _day) {
      history?.close();
      if (_day != null) {
        for (final read in _previews.values) {
          read.close();
        }
        _previews.clear();
      }
      _selectedDate = day;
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
      live.read(force: refreshLive || refreshActive),
      history!.read(force: refreshHistory),
    ]);
  }

  void recordActiveWorkout(Workout workout) {
    if (closed || _finishedIds.contains(workout.id)) return;
    _live.close();
    final names = active?.data?.muscleNames ?? const <int, String>{};
    _live = _liveRead(
      HomeLiveWorkout(
        workout,
        muscles: workout.muscleIdsByEngagement.map((id) => names[id]).whereType<String>().toList(),
      ),
    );
    _notify();
  }

  void started(Workout workout) {
    if (closed) return;
    recordActiveWorkout(workout);
    final programId = workout.programId;
    if (programId != null) unawaited(_refreshProgramStart(programId));
  }

  Future<void> _refreshProgramStart(String programId) async {
    final previous = programs;
    if (previous == null) return;
    final program = previous.data?.where((p) => p.id == programId).firstOrNull;
    if (program?.startDate != null) return;

    final updated = _programRead(previous.data);
    previous.close();
    programs = updated;
    invalidateTemplates(programId);
    await updated.read(force: true);
    if (identical(programs, updated)) await _loadProgramWorkouts();
  }

  void discarded(String id) {
    if (closed) return;
    final active = liveWorkout?.workout;
    final previous = history?.data;
    final programId =
        _awaitingHistory[id]?.programId ??
        previous?.where((row) => row.id == id).firstOrNull?.programId ??
        (active?.id == id ? active?.programId : null);
    if (programId != null) invalidateTemplates(programId);
    _finishedIds.add(id);
    _awaitingHistory = Map.unmodifiable(Map.of(_awaitingHistory)..remove(id));
    final day = _day;
    final monday = _monday;
    if (day != null && monday != null) {
      history?.close();
      history = _historyRead(monday, day, previous?.where((row) => row.id != id).toList());
    }
    if (active == null || active.id == id) {
      _live.close();
      _live = _liveRead();
    }
    _notify();
    unawaited(load(DateTime.now(), force: true));
  }

  void finished(Workout workout, {DateTime? now}) {
    if (closed) return;
    _finishedIds.add(workout.id);
    _live.close();
    _live = _liveRead();
    _awaitingHistory = Map.unmodifiable({..._awaitingHistory, workout.id: workout});
    final day = _day;
    final monday = _monday;
    invalidateTemplates(workout.programId);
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
    for (final read in _previews.values) {
      read.close();
    }
    history?.close();
    programs?.close();
    live.close();
    _changes.close();
  }
}
