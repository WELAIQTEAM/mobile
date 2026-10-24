enum LaunchDestinationType { firstOpen, auth, onboarding, home }

class LaunchDestination {
  const LaunchDestination(this.type, {this.subject});

  final LaunchDestinationType type;
  final String? subject;
}
