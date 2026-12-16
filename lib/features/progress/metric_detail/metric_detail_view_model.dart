import 'package:fitai/core/presentation/app_cubit.dart';
import 'package:fitai/core/presentation/displayable_error.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/progress/domain/repositories/progress_read_store.dart';
import 'package:fitai/features/progress/domain/use_cases/load_progress_week_use_case.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_navigator.dart';
import 'package:fitai/features/progress/metric_detail/metric_detail_presentation_view_state.dart';
import 'package:fitai/features/progress/progress/progress_week.dart';
import 'package:fitai/features/progress/progress/progress_week_selection.dart';

class MetricDetailViewModel extends AppCubit<MetricDetailViewState>
    with SubscriptionsMixin<MetricDetailViewState>, ProgressWeekSelection<MetricDetailViewState> {
  MetricDetailViewModel(super.initialState, this._navigator, this.reads, this.loadWeekUseCase);
  @override
  final LoadProgressWeekUseCase loadWeekUseCase;
  final MetricDetailNavigator _navigator;
  @override
  final ProgressReadStore reads;
  @override
  ProgressWeek? get visibleWeek => state.week;
  @override
  void displayWeek(ProgressWeek week) => safeEmit((state as MetricDetailPresentationViewState).copyWith(week));
  @override
  void showWeekError(DisplayableError error) => _navigator.showError(error);
  void navigateBack() => _navigator.close();
  @override
  void onInit() {
    selectedWeek = state.week?.start ?? selectedWeek;
    this <<
        reads.invalidations.listen(
          (_) => loadWeek(selectedWeek),
          onDone: () => safeEmit(MetricDetailPresentationViewState(state.measure, null)),
        );
    if (state.week == null) loadWeek(selectedWeek);
  }
}
