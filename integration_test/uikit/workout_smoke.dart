import '../smoke/fixture.dart';
import '../smoke/runner.dart';

void main() {
  final fixture = WorkoutFixture();
  runSmoke(() => startFixture(fixture), fixture: fixture);
}
