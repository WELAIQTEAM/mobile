# Визуальный аудит FitAI

Проверены 16 маршрутов и 29 экранных состояний из раздела Flows. Для 27 макетов есть два полноэкранных замера. Оформленный кадр прошёл у 11 из 27, плоский у 15 из 27. Три плоских кадра совпали со своим первым Flutter-контролем до пикселя. Три состояния одновременно выдержали оба порога Figma и строгую проверку Flutter. Тестовый рендерер использует размеры исходного узла, DPR 1 и шрифты приложения.

| Отчёт | Что можно проверить |
|---|---|
| [Типографика](typography_audit.md) | Шрифты и начертания, фактический кегль, цвет и прозрачность текста, замер до и после |
| [Реестр экрана и состояния](.goldens/audit/screens.md) | Актуальный результат каждой пары, владелец, Figma ID и Flutter-сценарий |
| [Поиск по слоям](.goldens/audit/layers.html) · [JSON](.goldens/audit/layers.json) | 8134 слоя, из них 5238 получили замер. 2534 находятся вне видимой области или имеют нулевую площадь. Ещё 362 видимые области относятся к двум недостижимым кадрам журнала |
| [Самостоятельные варианты UIKit](.goldens/audit/components.md) | 58 сценариев, из них 29 прошли, 28 выше порога, для glass_panel отсутствует PNG Figma |
| [82 состояния без отдельного дизайна](unreferenced_states.md) | Маршруты, вкладки, панели и переходные состояния, ссылки на каждый снятый Flutter PNG и тест |
| [Home и Progress](home_audit.md) · [Тренировочная сессия](workout_audit.md) · [Reorder](reorder_audit.md) · [Журнал](journal_audit.md) · [Завершение](completion_audit.md) | Исходные замеры, исправления, симптомы и ограничения каждого пакета |

## Замеры экранов

Ошибка — доля пикселей, где абсолютная разница хотя бы одного premultiplied RGBA-канала превышает 2 из 255. Допуск 10% включительно при одинаковых размерах. Значение контроля — количество изменившихся пикселей относительно первого плоского Flutter-снимка. Имена в колонке Flutter совпадают с префиксами PNG, точные имена обоих режимов заданы в [сценариях](fixtures/screen_scenarios.json). Вложенные области пересекаются. В обеих колонках «Слои >10%» учитывается видимая геометрия с клипом родителя. Отдельный исторический отчёт 518:6249 сохраняет прежнее округление и минимальный размер области 1 px.

| Узел Figma | Экран и состояние | Flutter-сценарий | Владелец | Оформление | Плоский | Контроль, px | Слои >10%¹ |
|---|---|---|---|---:|---:|---:|---:|
| [518:5600](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=518-5600) | Workout | `home_ready` | Home / Progress | [61.70%](.goldens/pages/HomePage/home_ready_comparison.png) | [48.32%](.goldens/pages/HomePage/home_ready_flat_comparison.png) | 26406 | 180 / 178 |
| [687:23057](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=687-23057) | Finish 4 · Home — today’s workout done | `home_done` | Home / Progress | [52.20%](.goldens/pages/HomePage/home_done_comparison.png) | [47.38%](.goldens/pages/HomePage/home_done_flat_comparison.png) | 24488 | 150 / 150 |
| [680:21127](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=680-21127) | P1 · Progress (full length) | `progress_month` | Home / Progress | [17.63%](.goldens/pages/ProgressPage/progress_month_comparison.png) | [16.05%](.goldens/pages/ProgressPage/progress_month_flat_comparison.png) | 71820 | 145 / 145 |
| [681:21206](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=681-21206) | P2 · Exercise progress (full length) | `exercise_month` | Home / Progress | [14.34%](.goldens/pages/ExerciseProgressPage/exercise_month_comparison.png) | [7.22%](.goldens/pages/ExerciseProgressPage/exercise_month_flat_comparison.png) | 66567 | 139 / 127 |
| [518:5716](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=518-5716) | Workout detail | `overview_route_scheduled` | Workout | [11.14%](.goldens/pages/WorkoutOverviewPage/overview_route_scheduled_comparison.png) | [7.98%](.goldens/pages/WorkoutOverviewPage/overview_route_scheduled_flat_comparison.png) | 17260 | 135 / 124 |
| [518:5780](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=518-5780) | Bottom sheet | `overview_route_actions` | Workout | [27.00%](.goldens/pages/WorkoutOverviewPage/overview_route_actions_comparison.png) | [22.15%](.goldens/pages/WorkoutOverviewPage/overview_route_actions_flat_comparison.png) | 17049 | 118 / 101 |
| [518:6249](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=518-6249) | Workout in progress — round skipped | `workout_styled` | Workout | [6.78%](.goldens/pages/WorkoutListView/workout_styled_comparison.png) | [5.58%](.goldens/pages/WorkoutListView/workout_flat_comparison.png) | 1563 | 292 / 281 |
| [552:9365](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=552-9365) | Workout in progress — scrolled D4 · docked gold header | `active_scrolled_full` | Workout | [6.76%](.goldens/pages/WorkoutListView/active_scrolled_full_comparison.png) | [5.07%](.goldens/pages/WorkoutListView/active_scrolled_full_flat_comparison.png) | 0 | 124 / 122 |
| [679:49088](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=679-49088) | Workout in progress — scrolled D4 · docked gold header | `list_duplicate` | Workout | [6.76%](.goldens/pages/WorkoutListView/list_duplicate_comparison.png) | [5.07%](.goldens/pages/WorkoutListView/list_duplicate_flat_comparison.png) | 0 | 124 / 122 |
| [687:23310](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=687-23310) | Finish 0 · Finish? — sets not logged | `list_finish` | Workout | [9.42%](.goldens/pages/WorkoutListView/list_finish_comparison.png) | [6.92%](.goldens/pages/WorkoutListView/list_finish_flat_comparison.png) | 154338 | 115 / 101 |
| [562:9961](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=562-9961) | Exercise video — D · exercise done → rest | `rest_screen_full` | Workout | [9.90%](.goldens/pages/WorkoutRestView/rest_screen_full_comparison.png) | [9.45%](.goldens/pages/WorkoutRestView/rest_screen_full_flat_comparison.png) | 1686 | 37 / 34 |
| [573:10188](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=573-10188) | Exercise video superset — S1 · Finish in top bar (same as workout) | `video_workout_full` | Workout | [5.02%](.goldens/pages/WorkoutVideoView/video_workout_full_comparison.png) | [4.84%](.goldens/pages/WorkoutVideoView/video_workout_full_flat_comparison.png) | 1107 | 49 / 46 |
| [679:44131](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=679-44131) | Exercise video superset — S1 · Finish in top bar (same as workout) | `video_duplicate` | Workout | [5.02%](.goldens/pages/WorkoutVideoView/video_duplicate_comparison.png) | [4.84%](.goldens/pages/WorkoutVideoView/video_duplicate_flat_comparison.png) | 1107 | 49 / 46 |
| [679:49884](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=679-49884) | Exercise video superset — S1 · Finish in top bar (same as workout) | `video_finish` | Workout | [12.42%](.goldens/pages/WorkoutVideoView/video_finish_comparison.png) | [8.69%](.goldens/pages/WorkoutVideoView/video_finish_flat_comparison.png) | 160893 | 69 / 52 |
| [532:7615](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=532-7615) | Workout log — 1 · opened | `workout_journal_full` | Workout | [7.11%](.goldens/pages/WorkoutVideoView/workout_journal_full_comparison.png) | [5.98%](.goldens/pages/WorkoutVideoView/workout_journal_full_flat_comparison.png) | 205 | 120 / 115 |
| [526:19384](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=526-19384) | Workout log — 2 · scrolled past Superset 2 | `workout_journal_scrolled_full` | Workout | [7.20%](.goldens/pages/WorkoutVideoView/workout_journal_scrolled_full_comparison.png) | [5.30%](.goldens/pages/WorkoutVideoView/workout_journal_scrolled_full_flat_comparison.png) | 0 | 110 / 105 |
| [544:8190](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=544-8190) | Reorder — L2 · A1 / A2 badge = inner handle | `reorder` | Координатор | [7.38%](.goldens/pages/WorkoutReorderPage/reorder_comparison.png) | [5.42%](.goldens/pages/WorkoutReorderPage/reorder_flat_comparison.png) | 17358 | 77 / 70 |
| [659:19766](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=659-19766) | J1 · Journal (full length) | `journal_list` | Journal / Finish | [36.48%](.goldens/pages/WorkoutJournalPage/journal_list_comparison.png) | [12.66%](.goldens/pages/WorkoutJournalPage/journal_list_flat_comparison.png) | 167078 | 269 / 220 |
| [661:21929](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=661-21929) | J8 · Year picker — synced history | `journal_list_years` | Journal / Finish | [21.66%](.goldens/pages/WorkoutJournalPage/journal_list_years_comparison.png) | [15.50%](.goldens/pages/WorkoutJournalPage/journal_list_years_flat_comparison.png) | 197988 | 167 / 141 |
| [661:22244](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=661-22244) | J8b · Year picker — first year | `journal_list_first_year` | Journal / Finish | [21.33%](.goldens/pages/WorkoutJournalPage/journal_list_first_year_comparison.png) | [15.73%](.goldens/pages/WorkoutJournalPage/journal_list_first_year_flat_comparison.png) | 226619 | 163 / 142 |
| [660:29762](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=660-29762) | J2 · Journal workout (full length) | `journal_history` | Journal / Finish | [10.53%](.goldens/pages/WorkoutJournalDetailsPage/journal_history_comparison.png) | [9.08%](.goldens/pages/WorkoutJournalDetailsPage/journal_history_flat_comparison.png) | 6858 | 389 / 379 |
| [660:30720](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=660-30720) | J3 · Journal workout — editing | `journal_editing` | Journal / Finish | [16.50%](.goldens/pages/WorkoutJournalDetailsPage/journal_editing_comparison.png) | [15.23%](.goldens/pages/WorkoutJournalDetailsPage/journal_editing_flat_comparison.png) | 2123 | 143 / 140 |
| [661:20406](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=661-20406) | J4 · More → workout actions | `journal_actions` | Journal / Finish | [29.85%](.goldens/pages/WorkoutJournalDetailsPage/journal_actions_comparison.png) | [16.05%](.goldens/pages/WorkoutJournalDetailsPage/journal_actions_flat_comparison.png) | 3606 | 166 / 139 |
| [661:20926](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=661-20926) | J6 · More → when excluded | `journal_excluded_actions` | Journal / Finish | — | — | — | — |
| [661:21447](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=661-21447) | J5 · Journal workout — excluded from stats | `journal_excluded` | Journal / Finish | — | — | — | — |
| [652:19670](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=652-19670) | Finish 2 v2 · Review & edit log (full) | `journal_edit` | Journal / Finish | [12.93%](.goldens/pages/WorkoutJournalDetailsPage/journal_edit_comparison.png) | [11.56%](.goldens/pages/WorkoutJournalDetailsPage/journal_edit_flat_comparison.png) | 9050 | 421 / 413 |
| [652:20863](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=652-20863) | Finish 3 v2 · Saved → share | `journal_share` | Journal / Finish | [16.71%](.goldens/pages/WorkoutJournalDetailsPage/journal_share_comparison.png) | [15.96%](.goldens/pages/WorkoutJournalDetailsPage/journal_share_flat_comparison.png) | 22070 | 90 / 89 |
| [696:1164](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=696-1164) | Finish 1h · Summary — roomy (full) | `completion_full` | Координатор | [9.84%](.goldens/pages/WorkoutCompletionPage/completion_full_comparison.png) | [7.99%](.goldens/pages/WorkoutCompletionPage/completion_full_flat_comparison.png) | 5797 | 82 / 77 |
| [698:1114](https://www.figma.com/design/MzVicagAf6UqosdvO5BUqF/?node-id=698-1114) | Finish 1h · Tap ✕ → Leave without saving? | `completion_leave` | Координатор | [23.68%](.goldens/pages/WorkoutCompletionPage/completion_leave_comparison.png) | [20.10%](.goldens/pages/WorkoutCompletionPage/completion_leave_flat_comparison.png) | 211173 | 97 / 85 |

J5 и J6 имеют обычные и плоские макеты. Сохранённый признак исключения тренировки из статистики отсутствует в модели и API, поэтому Flutter-сценарии для них недостижимы. Для Profile, Auth, Onboarding, Splash, Replace Exercise и выбора отдыха проверены Flows и локальные экспорты. Пользователь подтвердил отсутствие актуальных макетов. Старый Profile в разделе MVP UX не использовался для приёмки.

## Оставшиеся расхождения

- Home даёт наибольшую ошибку. Блок Program отсутствует на экране, его данные и реализация отложены в проекте. Поэтому карточка тренировки начинается на 246 px выше. В истории журнала календарь и нижняя панель расходятся с макетом даже при корректно выбранном годе.
- В 4020 видимых областях ошибка оформления выше 10%, в 3744 областях выше порога ошибка плоского кадра. Поиск по сценарию или Figma ID возвращает исходный и видимый прямоугольники в JSON, число ошибочных пикселей, строгую долю, RGB MAE и долю >16. Числа областей включают вложенные элементы, один и тот же пиксель может входить в несколько строк.
- Для 24 из 27 состояний изменился строгий Flutter-контроль. В таблице указано число пикселей. Новые контрольные PNG были зафиксированы на первом доступном плоском замере соответствующего сценария. Для ранее существовавшего 518:6249 сохранён оригинал. Отдельные дефекты исправлялись уже после этой фиксации.
- Нативные клавиатура, декодер видео и системный экран отправки не проходили попиксельного сравнения. В золотом тесте реальная страница видео получает фиксированный кадр. Внешняя авторизация открывается у провайдера.

### Самостоятельные компоненты выше порога

Размер, число пикселей и диагностические метрики для каждого примера есть в [отчёте по UIKit](.goldens/audit/components.md). Архивные образцы кнопок с прежней палитрой помечены в отчёте пакета Workout.

- CompletionMuscles — completion_muscles 19.14%, progress_muscles 27.22%.
- CompletionRecords — completion_records 11.45%.
- CompletionStatsToggle — completion_stats 20.63%.
- ExerciseHistoryChart — exercise_progress_chart 18.64%.
- ExerciseHistorySession — exercise_progress_history 21.82%.
- HomeFeaturedWorkoutCard — home_featured 12.12%.
- HomeWorkoutSections — home_workouts 10.88%.
- ProgressExerciseList — progress_exercises 13.58%.
- ProgressMetricStrip — exercise_progress_metrics 11.05%.
- ProgressRecordCard — progress_record 11.55%.
- ProgressVolumeCard — progress_volume 27.31%.
- UiKitActionSheet — exercise_sheet 21.31%.
- UiKitBottomNavigation — home_nav 12.31%.
- UiKitButton — active_button 97.93%, overview_button 98.76%.
- UiKitSetLog — active_set_log 10.47%.
- UiKitSetRow — active_set_completed 11.33%.
- UiKitSheetActionTile — sheet_action 18.77%.
- UiKitSheetActions — sheet_actions 18.54%.
- UiKitSheetExerciseHeader — sheet_exercise 17.78%.
- WorkoutOverviewLayout — overview_chips 18.93%, overview_hero 10.80%.
- WorkoutVideoDock — video_dock 15.21%.
- WorkoutVideoHeader — video_header 20.60%.
- WorkoutVideoTitle — video_title 11.98%.
- _NextCard — rest_next 26.09%.
- _StageTrack — overview_stages 13.51%.

## Повторный запуск

```sh
make screen-audit
make screen-audit-report
make workout-screen-audit
```

Первая команда создаёт текущие Flutter-снимки и пересчитывает весь реестр. Вторая работает по уже сохранённым кадрам. Третья отдельно проверяет исходный сценарий 518:6249. При превышении порога экрана или изменении строгого контроля команда отчёта возвращает код 1 после записи всех результатов. Локальные Figma-экспорты, регрессионные PNG и архив компонентов нужны для воспроизведения в другой копии проекта.

[Протокол захвата](.goldens/audit/final_capture.log) содержит 226 успешных тестовых сценариев. Обычный прогон без UIKIT_GOLDENS завершил 52 теста успешно, один исходный Counter smoke-тест ожидает отсутствующий на стартовом экране текст «0». Ошибка воспроизведена на снимке до аудита. Анализатор сообщил 56 замечаний против 61 в исходной копии. Оба предупреждения в bloc_extensions.dart воспроизводятся на исходном дереве, остальные сообщения информационные. Hot reload на Android-эмуляторе прошёл. Визуальные метрики получены в тестовом рендерере.

## Предыдущий проход

# Выверка компонентов FitAI

Галочка означает завершённый проход выверки. Основной процент — доля пикселей, у которых разница хотя бы одного канала RGBA с учётом прозрачности превышает 2 из 255 при 1×. Golden-сравнение с Figma проходит при одинаковых размерах кадра и ошибке до 10% включительно. Для остальных компонентов приведён последний сохранённый замер каждого сценария. В каталоге `.goldens/components/` лежат пройденные компоненты. Предыдущие локальные эталоны и отчёты сохранены в `.goldens/.components-before-review-zc0c1oy4.zip` с путями `components/<WidgetClass>/`.

- [ ] `CompletionMetrics` — completion_metrics 9.47%
- [ ] `CompletionMuscles` — completion_muscles 19.14%, progress_muscles 48.62%
- [ ] `CompletionRecords` — completion_records 36.12%
- [ ] `CompletionRing` — completion_ring 9.36%
- [ ] `CompletionStatsToggle` — completion_stats 27.71%
- [ ] `ExerciseHistoryChart` — exercise_progress_chart 62.55%
- [ ] `ExerciseHistorySession` — exercise_progress_history 42.61%
- [ ] `HomeCollapsingHeader` — home_header 9.61%
- [ ] `HomeFeaturedWorkoutCard` — home_featured 13.85%, today_card 47.44%
- [x] `HomeWeekCalendar` — home_days 5.71%, home_week 9.62%, home_week_isolated 5.58%
- [ ] `HomeWorkoutSections` — home_workouts 11.94%
- [ ] `ProgressExerciseList` — progress_exercises 37.27%
- [ ] `ProgressMetricStrip` — exercise_progress_metrics 35.81%
- [ ] `ProgressMetrics` — progress_metrics 34.04%
- [ ] `ProgressRecordCard` — progress_record 37.34%
- [ ] `ProgressVolumeCard` — progress_volume 63.13%
- [ ] `UiKitActionSheet` — exercise_sheet 21.54%
- [x] `UiKitActiveExerciseCard` — active_exercise 6.64%, active_exercise_current 5.67%
- [x] `UiKitActiveSuperset` — active_superset 7.98%
- [ ] `UiKitBottomNavigation` — home_nav 16.43%
- [ ] `UiKitButton` — active_button 97.93%, overview_add 9.79%, overview_button 30.58%, overview_start 5.28%
- [ ] `UiKitExerciseCard` — overview_exercise 9.14%
- [x] `UiKitExerciseItem` — active_exercise_head 8.25%, active_exercise_head_scene 8.86%
- [x] `UiKitGradientSurface` — superset_surface 0.56%
- [ ] `UiKitGlassPanel` — замера пока нет
- [ ] `UiKitOverviewSuperset` — overview_superset 11.35%
- [ ] `UiKitSetLog` — active_set_log 10.78%
- [ ] `UiKitSetRow` — active_set_completed 12.13%, active_set_current 7.68%, active_set_skipped 8.91%, active_set_waiting 5.89%
- [ ] `UiKitSheetActionTile` — sheet_action 18.74%
- [ ] `UiKitSheetActions` — sheet_actions 18.63%
- [ ] `UiKitSheetExerciseHeader` — sheet_exercise 17.79%
- [ ] `UiKitWorkoutCard` — available_card 7.86%, home_completed 10.83%, up_next 50.16%
- [ ] `UiKitWorkoutProgress` — active_progress 8.76%
- [ ] `UiKitWorkoutScale` — active_scale 6.23%
- [ ] `WorkoutExerciseGroups` — active_warmup 7.62%
- [ ] `WorkoutListAppBar` — active_compact_header 25.39%
- [ ] `WorkoutOverviewLayout` — overview_chips 20.09%, overview_hero 10.65%
- [ ] `WorkoutVideoDock` — video_dock 15.38%
- [ ] `WorkoutVideoHeader` — video_header 12.01%
- [ ] `WorkoutVideoModeSelector` — video_mode 9.70%
- [ ] `WorkoutVideoTitle` — video_title 12.19%
- [ ] `_NextCard` — rest_next 26.09%
- [ ] `_RestClock` — rest_timer 9.85%
- [ ] `_StageTrack` — overview_stages 16.02%


## Экран тренировки 518:6249

[Отчёт по 449 слоям](.goldens/pages/WorkoutListView/workout_layers.html) охватывает кадр 393 × 2415 при 1×. В отчёте доступны поиск по названию, значению или ID и оба сравнения с Figma. Основная ошибка составляет 5,61% с плоской заливкой и 6,81% с градиентами. Строгая разница — 11,29% и 51,93% соответственно. Верхняя и нижняя системные области воспроизведены тестовой сценой.

Для повторной проверки выполните `make workout-screen-audit`. Команда обновляет оба снимка Flutter и отчёт. Любое изменение плоского кадра относительно локального контрольного снимка `workout_flat_regression.png` завершает проверку с ошибкой. Исходная контрольная версия фиксирует текущий Flutter UI вместе с известными отличиями от Figma. После принятого изменения дизайна контрольный снимок обновляется отдельно. Для другой рабочей копии понадобятся два PNG-эталона Figma и контрольный снимок из локального каталога `.goldens/pages/WorkoutListView/`.
