class CoachSelectionInitialParams {
  const CoachSelectionInitialParams();

  static CoachSelectionInitialParams fromRouteExtra(Object? extra) =>
      extra is CoachSelectionInitialParams ? extra : const CoachSelectionInitialParams();
}
