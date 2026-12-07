enum ProfileUnit {
  weight('Weight', 'kg', 'lb'),
  height('Height', 'cm', 'ft'),
  distance('Distance', 'km', 'mi');

  const ProfileUnit(this.title, this.metric, this.imperial);
  final String title, metric, imperial;
}

class ProfileUnits {
  const ProfileUnits() : _imperial = const {};
  ProfileUnits.fromImperial(Iterable<ProfileUnit> units) : _imperial = Set.unmodifiable(units);
  final Set<ProfileUnit> _imperial;

  bool isImperial(ProfileUnit unit) => _imperial.contains(unit);
  String label(ProfileUnit unit) => isImperial(unit) ? unit.imperial : unit.metric;
  String get summary => '${label(ProfileUnit.weight)} · ${label(ProfileUnit.height)}';
  String weightLabel(int kg) => isImperial(ProfileUnit.weight) ? '${(kg * 2.20462262).round()} lb' : '$kg kg';

  ProfileUnits select(ProfileUnit unit, bool imperial) => ProfileUnits.fromImperial({
    ..._imperial.where((value) => value != unit),
    if (imperial) unit,
  });
}
