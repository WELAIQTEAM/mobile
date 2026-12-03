import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/progress/data/progress_reads.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_navigator.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/progress/progress/progress_week_selection.dart';
import 'package:fitai/features/workouts/domain/repositories/workout_repository.dart';

class MetricDetailViewModel extends AppCubit<MetricDetailViewState>
    with SubscriptionsMixin<MetricDetailViewState>, ProgressWeekSelection<MetricDetailViewState> {
  MetricDetailViewModel(super.initialState, this._navigator, this.reads, this.workoutRepository);
  final MetricDetailNavigator _navigator;
  @override
  final ProgressReads reads;
  @override
  final WorkoutRepository workoutRepository;
  @override
  ProgressWeek? get visibleWeek => state.week;
  @override
  void displayWeek(ProgressWeek week) => emit((state as MetricDetailPresentationViewState).copyWith(week));
  @override
  void showWeekError(DisplayableError error) => _navigator.showError(error);
  void navigateBack() => _navigator.close();
  @override
  void onInit() {
    selectedWeek = state.week?.start ?? selectedWeek;
    this << reads.invalidations.listen((_) => loadWeek(selectedWeek));
    if (state.week == null) loadWeek(selectedWeek);
  }
}
