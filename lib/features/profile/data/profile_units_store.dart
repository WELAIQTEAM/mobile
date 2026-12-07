import 'dart:async';

import 'package:fitai/features/profile/domain/model/profile_units.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileUnitsStore {
  ProfileUnitsStore(this._preferences);
  final SharedPreferences _preferences;
  static const _key = 'profile.units.imperial';

  final _changes = StreamController<ProfileUnits>.broadcast();
  Stream<ProfileUnits> get changes => _changes.stream;
  Future<void> close() => _changes.close();

  late ProfileUnits _saved = _load();
  ProfileUnits read() => _saved;

  ProfileUnits _load() {
    final names = _preferences.getStringList(_key) ?? const <String>[];
    return ProfileUnits.fromImperial(ProfileUnit.values.where((unit) => names.contains(unit.name)));
  }

  Future<void> save(ProfileUnits units) async {
    if (!await _preferences.setStringList(_key, [
      for (final unit in ProfileUnit.values)
        if (units.isImperial(unit)) unit.name,
    ])) {
      throw StateError('Could not persist profile units');
    }
    _saved = units;
    if (!_changes.isClosed) _changes.add(units);
  }
}
