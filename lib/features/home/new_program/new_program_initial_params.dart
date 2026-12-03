class NewProgramInitialParams {
  const NewProgramInitialParams();
  static NewProgramInitialParams fromRouteExtra(Object? extra) =>
      extra is NewProgramInitialParams ? extra : const NewProgramInitialParams();
}
