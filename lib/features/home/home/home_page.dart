import 'package:fitai/core/presentation/fit_theme.dart';
import 'package:fitai/core/presentation/fit_widgets.dart';
import 'package:fitai/core/utils/mvp_extensions.dart';
import 'package:fitai/features/home/home/home_initial_params.dart';
import 'package:fitai/features/home/home/home_presentation_view_state.dart';
import 'package:fitai/features/home/home/home_view_model.dart';
import 'package:fitai/features/workouts/domain/model/workout_summary.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget with HasInitialParams {
  const HomePage({super.key, required this.initialParams});

  @override
  final HomeInitialParams initialParams;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with ViewModelStateMixinAuto<HomeViewState, HomeViewModel, HomePage> {
  @override
  Widget build(BuildContext context) => Scaffold(
    bottomNavigationBar: NavigationBar(
      selectedIndex: 0,
      destinations: [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: 'Главная',
        ),
        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined),
          label: 'Журнал',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          label: 'Профиль',
        ),
      ],
    ),
    body: SafeArea(
      child: stateObserver(
        builder: (context, state) {
          if (state.isLoading && state.workouts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          final nextWorkout = state.nextWorkout;
          final lastWorkout = state.lastWorkout;
          return RefreshIndicator(
            onRefresh: viewModel.load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              children: [
                _header(state),
                const SizedBox(height: 30),
                Text(
                  _todayLabel(),
                  style: const TextStyle(
                    color: FitColors.accent,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  nextWorkout == null
                      ? '${state.userName.isEmpty ? 'Вы' : state.userName}, следующий шаг — за вами.'
                      : '${state.userName.isEmpty ? 'Вы' : state.userName}, сегодня — день тренировки.',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 28),
                if (nextWorkout != null)
                  _plannedWorkout(nextWorkout, state)
                else if (state.canRetryLoad)
                  _loadFailedCard()
                else
                  _emptyWorkout(state),
                const SizedBox(height: 28),
                if (nextWorkout != null) _week(state),
                if (state.upcomingWorkouts.length > 1) ...[
                  const SizedBox(height: 24),
                  _laterWorkouts(state.upcomingWorkouts.skip(1)),
                ],
                if (nextWorkout == null && lastWorkout != null) _rhythm(state),
                if (lastWorkout != null) ...[
                  const SizedBox(height: 24),
                  _lastWorkout(lastWorkout),
                ],
              ],
            ),
          );
        },
      ),
    ),
  );

  Widget _header(HomeViewState state) => Row(
    children: [
      Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: FitColors.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: const Text(
          'APP',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11),
        ),
      ),
      const Spacer(),
      CircleAvatar(
        backgroundColor: FitColors.surfaceSoft,
        child: Text(
          _initials(state.userName),
          style: const TextStyle(color: FitColors.text),
        ),
      ),
    ],
  );

  Widget _plannedWorkout(WorkoutSummary workout, HomeViewState state) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        workout.status == 'in_progress' ? 'ТЕКУЩАЯ' : 'БЛИЖАЙШАЯ',
        style: const TextStyle(
          color: FitColors.accent,
          fontWeight: FontWeight.w700,
          fontSize: 12,
          letterSpacing: 1.2,
        ),
      ),
      const SizedBox(height: 10),
      FitCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _scheduledLabel(workout),
              style: const TextStyle(color: FitColors.accent),
            ),
            const SizedBox(height: 10),
            Text(workout.title, style: Theme.of(context).textTheme.titleLarge),
            if (workout.notes?.isNotEmpty == true) ...[
              const SizedBox(height: 6),
              Text(
                workout.notes!,
                style: const TextStyle(color: FitColors.muted),
              ),
            ],
            if (state.upcomingPlan case final plan?) ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _homeMetric('${plan.plan.length}', 'упражнения'),
                  ),
                  Expanded(
                    child: _homeMetric('${plan.workingSetCount}', 'подходов'),
                  ),
                ],
              ),
            ],
            if (state.firstExercise case final first?) ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: FitImage(url: first.imageUrl, width: 48, height: 48),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      workout.status == 'in_progress'
                          ? 'Первое упражнение: ${first.name}'
                          : 'Начнём с ${first.name}',
                      style: const TextStyle(
                        color: FitColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 22),
            FilledButton(
              onPressed: () => viewModel.openWorkout(workout.id),
              child: const Text('Открыть тренировку'),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _homeMetric(String value, String label) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        value,
        style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
      ),
      Text(label, style: const TextStyle(color: FitColors.muted, fontSize: 11)),
    ],
  );

  Widget _laterWorkouts(Iterable<WorkoutSummary> workouts) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Следующие тренировки',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 12),
      for (final workout in workouts) ...[
        FitCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _scheduledLabel(workout),
                      style: const TextStyle(color: FitColors.accent),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      workout.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => viewModel.openWorkout(workout.id),
                icon: const Icon(Icons.arrow_forward),
                tooltip: 'Открыть тренировку',
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
      ],
    ],
  );

  Widget _emptyWorkout(HomeViewState state) => FitCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.calendar_month_outlined,
          color: FitColors.accent,
          size: 34,
        ),
        const SizedBox(height: 18),
        Text('Пока без плана', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        const Text(
          'Ближайшей тренировки нет. Создайте её заранее, чтобы в зале сразу перейти к делу.',
          style: TextStyle(color: FitColors.muted, height: 1.4),
        ),
        const SizedBox(height: 22),
        FilledButton(
          onPressed: state.isCreating ? null : viewModel.createWorkout,
          child: Text(state.isCreating ? 'Создаём…' : 'Создать тренировку'),
        ),
        const SizedBox(height: 10),
        const Center(
          child: Text(
            'Или повторите тренировку из журнала',
            style: TextStyle(color: FitColors.muted, fontSize: 12),
          ),
        ),
      ],
    ),
  );

  Widget _loadFailedCard() => FitCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Не удалось загрузить тренировки',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: viewModel.load,
          child: const Text('Повторить загрузку'),
        ),
      ],
    ),
  );

  Widget _rhythm(HomeViewState state) {
    final today = DateTime.now();
    final monday = DateTime(
      today.year,
      today.month,
      today.day,
    ).subtract(Duration(days: today.weekday - 1));
    final completed = state.workouts.where((workout) {
      final finished = workout.finishedAtMs;
      return workout.status == 'finished' &&
          finished != null &&
          !DateTime.fromMillisecondsSinceEpoch(finished).isBefore(monday);
    }).toList();
    final minutes = completed.fold<int>(
      0,
      (sum, workout) => sum + (workout.duration?.inMinutes ?? 0),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ритм уже есть', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        FitCard(
          child: Row(
            children: [
              Expanded(
                child: _homeMetric(
                  '${completed.length}',
                  'тренировок на неделе',
                ),
              ),
              Expanded(child: _homeMetric('$minutes мин', 'в движении')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _week(HomeViewState state) {
    final today = DateTime.now();
    final monday = today.subtract(Duration(days: today.weekday - 1));
    const labels = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ваша неделя', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        FitCard(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Row(
            children: List.generate(7, (index) {
              final date = monday.add(Duration(days: index));
              final hasWorkout = state.workouts.any((workout) {
                final scheduled = workout.scheduledDate;
                return scheduled != null && _sameDay(scheduled, date);
              });
              final isToday = _sameDay(date, today);
              return Expanded(
                child: Column(
                  children: [
                    Text(
                      labels[index],
                      style: const TextStyle(
                        color: FitColors.muted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 9),
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: isToday
                          ? FitColors.primary
                          : Colors.transparent,
                      child: Text(
                        '${date.day}',
                        style: const TextStyle(
                          color: FitColors.text,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    CircleAvatar(
                      radius: 2,
                      backgroundColor: hasWorkout
                          ? FitColors.accent
                          : Colors.transparent,
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _lastWorkout(WorkoutSummary workout) => FitCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Последняя: ${workout.title}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 5),
        Text(
          _finishedLabel(workout),
          style: const TextStyle(color: FitColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 10),
        TextButton.icon(
          onPressed: () => viewModel.openWorkout(workout.id),
          icon: const Icon(Icons.arrow_forward),
          label: const Text('Открыть тренировку'),
        ),
      ],
    ),
  );

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _initials(String name) {
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    return words.isEmpty
        ? 'Я'
        : words.take(2).map((word) => word[0].toUpperCase()).join();
  }

  String _todayLabel() =>
      '${_weekday(DateTime.now())}, ${DateTime.now().day} ${_month(DateTime.now().month)}'
          .toUpperCase();

  String _scheduledLabel(WorkoutSummary workout) {
    if (workout.status == 'in_progress') return 'В процессе';
    final date = workout.scheduledDate;
    if (date == null) return 'Запланирована';
    return _sameDay(date, DateTime.now())
        ? 'Сегодня'
        : '${date.day} ${_month(date.month)}';
  }

  String _finishedLabel(WorkoutSummary workout) {
    final finished = workout.finishedAtMs;
    if (finished == null) return 'Завершена';
    final date = DateTime.fromMillisecondsSinceEpoch(finished);
    final minutes = workout.duration?.inMinutes;
    return '${date.day} ${_month(date.month)}${minutes == null ? '' : ' · $minutes мин'}';
  }

  String _weekday(DateTime date) => const [
    'понедельник',
    'вторник',
    'среда',
    'четверг',
    'пятница',
    'суббота',
    'воскресенье',
  ][date.weekday - 1];
  String _month(int number) => const [
    'января',
    'февраля',
    'марта',
    'апреля',
    'мая',
    'июня',
    'июля',
    'августа',
    'сентября',
    'октября',
    'ноября',
    'декабря',
  ][number - 1];
}
