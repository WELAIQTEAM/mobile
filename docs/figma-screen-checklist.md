# Сверка экранов FitAI с Figma

Устройство первого прохода — Android RFGL74MYRAX. Для просмотра рабочего приложения используем profile-сборку с `--dart-define=APP_ENV=production --dart-define=SHOW_PERFORMANCE_OVERLAY=false`. Пустой флажок означает, что сценарий ожидает сверки в этом проходе. Имена сценариев соответствуют сохранённым экспортам. Для экранов без экспорта сначала привязываем состояния к узлам Figma. Маршрут /auth открывает экран приветствия.

Ставим отметку после сравнения одного и того же состояния на устройстве и в Figma. Экспортируем макет в масштабе нативного снимка и проверяем совпадение обеих сторон в пикселях после одинаковой обрезки. При расхождении размеров уточняем масштаб и границы. Возле принятого сценария указываем путь к report.json. Открытые расхождения записываем рядом с флажком. [Пути и формат артефактов](../README.md#local-uikit-screenshot-tests)

## Первый запуск и программа

### Заставка

- [ ] [splash](../test/uikit/figma/pages/SplashPage/splash.json)

### Приветствие

- [ ] [welcome](../test/uikit/figma/pages/FirstOpenPage/welcome.json)

### Онбординг

- [ ] Уточнить узлы Figma и сверить экран.

### Выбор тренера

- [ ] [coach_selection](../test/uikit/figma/pages/CoachSelectionPage/coach_selection.json)

### Подключение ассистента

- [ ] [chat_gpt_setup](../test/uikit/figma/pages/ChatGptSetupPage/chat_gpt_setup.json)

### Новая программа

- [ ] [new_program](../test/uikit/figma/pages/NewProgramPage/new_program.json)

## Главная и тренировка

### Главная

- [x] [home](../test/uikit/figma/pages/HomePage/home.json) — 05.12.2026, Android SM-A376E. Программа с тремя фазами, семь упражнений сегодня, три доступные тренировки. Снимок и экспорт 1080 × 5719 px. После исключения системных областей у 2,53% пикселей разница превышает 16 из 255 хотя бы в одном канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/HomePage/home/android/SM_A376E/comparison.png) · [Отчёт](../build/uikit-goldens/figma/pages/HomePage/home/android/SM_A376E/report.json)
- [x] [Главный экран после тренировки](../test/uikit/figma/pages/HomePage/home_done.json) — 06.12.2026, SM-A376E. Карточка Done today, недельный счётчик и отметка в календаре. Снимок 1080 × 4435 px, у 4,74% пикселей разница выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/HomePage/home_done/android/SM_A376E/comparison.png)
  - Отложены подпись автора программы и место тренировки. Частота в шапке рассчитана как среднее по программе при целом результате.
  - В Flutter-регрессии остались два расхождения с прежними эталонами. Недельный календарь имеет высоту 132, в эталоне 116. У нижней навигации отличаются 1364 пикселя. Эталоны этих компонентов сохранены.

### Обзор тренировки

- [x] [exercise_actions](../test/uikit/figma/pages/WorkoutOverviewPage/exercise_actions.json) — 05.12.2026, SM-A376E. У панели 377 × 376 логических пикселей, отступы по бокам и снизу по 8. Для самой панели доля пикселей с разницей >16 в канале RGB составила 2,63%, для всего кадра — 5,46%. В Figma под панелью показана другая версия обзора: восемь упражнений и описание на 16 логических пикселей ниже. В приложении под меню остаётся открытая тренировка. Проверено открытие из строки упражнения на production. [Сравнение панели](../build/uikit-goldens/figma/components/UiKitActionSheet/exercise_actions/android/SM_A376E/comparison.png) · [Сравнение полного кадра](../build/uikit-goldens/figma/pages/WorkoutOverviewPage/exercise_actions/android/SM_A376E/comparison.png) · [Отчёт](../build/uikit-goldens/figma/pages/WorkoutOverviewPage/exercise_actions/android/SM_A376E/report.json)
- [x] [overview](../test/uikit/figma/pages/WorkoutOverviewPage/overview.json) — 05.12.2026, SM-A376E. Обзор с семью упражнениями и двумя суперсетами. Нативное сравнение 1080 × 4092 px, у 2,06% сравниваемых пикселей разница >16 в канале RGB. На production проверены открытие и прокрутка. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutOverviewPage/overview/android/SM_A376E/comparison.png) · [Отчёт](../build/uikit-goldens/figma/pages/WorkoutOverviewPage/overview/android/SM_A376E/report.json)

При первой сверке полных Flutter-снимков расхождение составило 909 пикселей для обзора и 1532 для меню. После исправления свечения полный снимок обзора обновлён. В компонентных голденах обзора остаются расхождения в тексте, в том числе 35 пикселей у карточки упражнения.

### Порядок упражнений

- [ ] [reorder](../test/uikit/figma/pages/WorkoutReorderPage/reorder.json)

### Замена упражнения

- [ ] Уточнить узлы Figma и сверить экран.

### Длительность отдыха

- [ ] Уточнить узлы Figma и сверить экран.

### Активная тренировка

- [x] [Все подходы отмечены в режиме списка](../test/uikit/figma/pages/WorkoutPage/active_complete.json) — Samsung SM-A376E, 1080 × 7118 px. В макете выполнены 15 из 17 подходов, два пропущены. Полная шкала и кнопка Finish workout в конце списка. Доля пикселей с расхождением выше 16 в канале RGB — 2,00%. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutPage/active_complete/android/SM_A376E/comparison.png)
- [x] [Выход из активной тренировки](../test/uikit/figma/pages/WorkoutPage/active_leave.json) — SM-A376E, 1080 × 2341 px, 2,08% пикселей с расхождением выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutPage/active_leave/android/SM_A376E/comparison.png)
- [ ] [active_list](../test/uikit/figma/pages/WorkoutPage/active_list.json)
- [x] [Свёрнутая шапка во время отдыха между раундами](../test/uikit/figma/pages/WorkoutPage/active_rest.json) — SM-A376E, 1080 × 2341 px. После подсветки следующего подхода доля пикселей с расхождением выше 16 в канале RGB снизилась с 7,36% до 2,57%. Отличаются оттенки сегментов прогресса в шапке. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutPage/active_rest/android/SM_A376E/comparison.png)
- [ ] [active_scrolled](../test/uikit/figma/pages/WorkoutPage/active_scrolled.json)
- [x] [Старт тренировки в режиме списка](../test/uikit/figma/pages/WorkoutPage/active_start.json) — сверка на SM-A376E, 1080 × 6733 px. У 1,55% пикселей расхождение выше 16 в канале RGB. Отличаются первый сегмент прогресса и свечение Finish. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutPage/active_start/android/SM_A376E/comparison.png)
- [x] [Подтверждение Finish из списка](../test/uikit/figma/pages/WorkoutPage/finish_list.json) — Samsung SM-A376E, 12 неотмеченных подходов. Доля пикселей с расхождением выше 16 в канале RGB — 3,34% по экрану и 6,02% по шторке. Свечение основной кнопки выходит за её границы. Discard workout отключён до поддержки сброса тренировки. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutPage/finish_list/android/SM_A376E/comparison.png)
- [ ] [finish_video](../test/uikit/figma/pages/WorkoutPage/finish_video.json)
- [x] [Меню «…» в открытом журнале видео](../test/uikit/figma/pages/WorkoutPage/journal_exercise.json) — Samsung SM-A376E, 1080 × 2341 px, 0,85% пикселей с расхождением выше 16 в канале RGB. Проверен переход из шторки упражнения и выбор заметки, пропуска и удаления в тестах. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutPage/journal_exercise/android/SM_A376E/comparison.png)
- [x] [Меню упражнения в режиме списка](../test/uikit/figma/pages/WorkoutPage/list_exercise.json) — Samsung SM-A376E, доля пикселей с отклонением выше 16 в канале RGB: панель 2,55%, полный кадр 14,89%. За панелью видна актуальная шапка активной тренировки. [Сравнение панели](../build/uikit-goldens/figma/components/JournalExerciseSheet/list_actions/android/SM_A376E/comparison.png)
- [x] [История из See all sessions](../test/uikit/figma/pages/WorkoutPage/list_sessions.json) — Samsung SM-A376E, доля пикселей с отклонением выше 16 в канале RGB: панель 2,54%, полный кадр 25,69%. В макете панель выходит за нижнюю границу кадра на 24 логических пикселя. На Samsung верх панели расположен на 47 физических пикселей выше для учёта нижней безопасной области. За панелью видна актуальная шапка активной тренировки. [Сравнение панели](../build/uikit-goldens/figma/components/JournalExerciseSheet/list_sessions/android/SM_A376E/comparison.png)
- [ ] [note_empty](../test/uikit/figma/pages/WorkoutPage/note_empty.json)
- [ ] [note_filled](../test/uikit/figma/pages/WorkoutPage/note_filled.json)
- [ ] [note_saved](../test/uikit/figma/pages/WorkoutPage/note_saved.json)
- [ ] [video_actions](../test/uikit/figma/pages/WorkoutPage/video_actions.json)
- [x] [Открытая шторка упражнения](../test/uikit/figma/pages/WorkoutPage/video_journal.json) — Samsung SM-A376E, 1080 × 3067 px, 2,69% пикселей с расхождением выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutPage/video_journal/android/SM_A376E/comparison.png)
- [x] [История в прокрученной шторке упражнения](../test/uikit/figma/pages/WorkoutPage/video_journal_scrolled.json) — Samsung SM-A376E, 1080 × 2341 px, 5,90% пикселей с расхождением выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutPage/video_journal_scrolled/android/SM_A376E/comparison.png)
- [x] [Таймер отдыха между раундами в видеорежиме](../test/uikit/figma/pages/WorkoutPage/workout_rest.json) — Samsung SM-A376E, 1080 × 2341 px, 3,08% пикселей с расхождением выше 16 в канале RGB. По согласованию свечение Skip rest плавно выходит за границы нижнего блока. В Figma оно обрезано. Кольцо показывает прошедшую долю фактического интервала. Проверены команды −15s, +15s и Skip rest. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutPage/workout_rest/android/SM_A376E/comparison.png)
- [x] [Видеотренировка, второй раунд суперсета](../test/uikit/figma/pages/WorkoutPage/workout_video.json) — Samsung SM-A376E, 1080 × 2341 px, 1,75% пикселей с расхождением выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutPage/workout_video/android/SM_A376E/comparison.png)

### Завершение тренировки

- [x] [Workout saved · Show it off](../test/uikit/figma/pages/WorkoutJournalDetailsPage/share.json) — 06.12.2026, SM-A376E, режим share маршрута `/journal/details`. Снимок 1080 × 2341 px. Доля пикселей с разницей выше 16 в канале RGB — 4,07%. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutJournalDetailsPage/share/android/SM_A376E/comparison.png)

- [ ] [leave](../test/uikit/figma/pages/WorkoutCompletionPage/leave.json)
- [x] [Итоги тренировки](../test/uikit/figma/pages/WorkoutCompletionPage/summary.json) — 06.12.2026, SM-A376E, маршрут `/workout/completion`. Сравнение полного экрана 1080 × 3059 px на данных макета. У 2,94% сравниваемых пикселей разница превышает 16 в канале RGB. Полосы нагрузки отражают фактическую долю каждой группы мышц. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutCompletionPage/summary/android/SM_A376E/comparison.png) · [Отчёт](../build/uikit-goldens/figma/pages/WorkoutCompletionPage/summary/android/SM_A376E/report.json)

## Журнал и прогресс

### Календарь тренировок

Вход с главного экрана через **See month**, маршрут `/journal`. Сверка на SM-A376E по снимкам 1080 × 2341 px. Проценты показывают долю сравниваемых пикселей, у которых хотя бы один канал RGB отличается более чем на 16 из 255.

- [x] Сегодня с тренировкой — 1,94%. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutJournalPage/journal/android/SM_A376E/comparison.png) · [Отчёт](../build/uikit-goldens/figma/pages/WorkoutJournalPage/journal/android/SM_A376E/report.json)
- [x] Прошлый день с завершённой тренировкой — 2,37%. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutJournalPage/calendar_done/android/SM_A376E/comparison.png) · [Отчёт](../build/uikit-goldens/figma/pages/WorkoutJournalPage/calendar_done/android/SM_A376E/report.json)
- [x] Прошлый день без тренировки — 1,68%. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutJournalPage/calendar_empty/android/SM_A376E/comparison.png) · [Отчёт](../build/uikit-goldens/figma/pages/WorkoutJournalPage/calendar_empty/android/SM_A376E/report.json)
- [x] Будущий день с тренировкой по плану — 2,14%. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutJournalPage/calendar_planned/android/SM_A376E/comparison.png) · [Отчёт](../build/uikit-goldens/figma/pages/WorkoutJournalPage/calendar_planned/android/SM_A376E/report.json)
- [x] Будущий день отдыха — 1,68%. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutJournalPage/calendar_future_empty/android/SM_A376E/comparison.png) · [Отчёт](../build/uikit-goldens/figma/pages/WorkoutJournalPage/calendar_future_empty/android/SM_A376E/report.json)

Для завершённой тренировки приложение показывает `Done`. История API не передаёт признак внеплановой тренировки для уточнения `Extra workout` из макета.

### Детали записи

- [ ] [edited](../test/uikit/figma/pages/WorkoutJournalDetailsPage/edited.json)
- [x] [Детали завершённой тренировки из All workouts](../test/uikit/figma/pages/WorkoutJournalDetailsPage/history.json) — SM-A376E, 1080 × 6810 px, 1,76% пикселей с расхождением выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutJournalDetailsPage/history/android/SM_A376E/comparison.png)
- [x] [Review & edit log после тренировки](../test/uikit/figma/pages/WorkoutJournalDetailsPage/review.json) — Samsung SM-A376E, 1080 × 6964 px. Доля пикселей с отклонением выше 16 в канале RGB — 2,02%. [Сравнение](../build/uikit-goldens/figma/pages/WorkoutJournalDetailsPage/review/android/SM_A376E/comparison.png)

### Прогресс

- [x] [Прогресс](../test/uikit/figma/pages/ProgressPage/progress.json) — Samsung SM-A376E, весь экран 5,00% пикселей с расхождением выше 16 в канале RGB, карточка Sets per muscle 2,83%. Проверены заполнение от нуля, конечные значения и режим уменьшенного движения. [Сравнение кругов](../build/uikit-goldens/figma/components/ProgressMuscleCard/week/android/SM_A376E/comparison.png)
- [x] [History → All workouts](../test/uikit/figma/pages/AllWorkoutsPage/all_workouts.json) — SM-A376E, 2,54% пикселей с расхождением выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/AllWorkoutsPage/all_workouts/android/SM_A376E/comparison.png)

### Показатели прогресса

- [x] [Sets per muscle](../test/uikit/figma/pages/MetricDetailPage/sets-per-muscle.json) — SM-A376E, 1080 × 2352 px, 2,29% пикселей с расхождением выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/MetricDetailPage/sets-per-muscle/android/SM_A376E/comparison.png)
- [x] [Sets](../test/uikit/figma/pages/MetricDetailPage/sets.json) — SM-A376E, 1080 × 2957 px, 4,95% пикселей с расхождением выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/MetricDetailPage/sets/android/SM_A376E/comparison.png)
- [x] [Volume](../test/uikit/figma/pages/MetricDetailPage/volume.json) — SM-A376E, 1080 × 2517 px, 5,34% пикселей с расхождением выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/MetricDetailPage/volume/android/SM_A376E/comparison.png)

### Все упражнения

- [x] [All exercises](../test/uikit/figma/pages/AllExercisesPage/all_exercises.json) — SM-A376E, 1080 × 2693 px, 2,75% пикселей с расхождением выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/AllExercisesPage/all_exercises/android/SM_A376E/comparison.png)

### Прогресс упражнения

- [x] [Exercise progress](../test/uikit/figma/pages/ExerciseProgressPage/exercise_progress.json) — SM-A376E, 1080 × 3224 px, 1,99% пикселей с расхождением выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/ExerciseProgressPage/exercise_progress/android/SM_A376E/comparison.png)

## Профиль

Сверка 06.12.2026. В макете удаления на фоне осталась строка Analytics, а в макете выхода показана прежняя версия профиля. Поэтому для панелей приведены две метрики. Выбор единиц сохраняется на устройстве. Подтверждение удаления отключено в текущей реализации.

У четырёх соседних экранов (программа, напоминания, подписка и агенты) текущие снимки расходятся со старыми эталонами. Предыдущая версия раскладки воспроизводит те же снимки попиксельно.

- [x] [Профиль](../test/uikit/figma/pages/ProfilePage/profile.json) — SM-A376E, 1080 × 3191 px, 3,67% пикселей с разницей выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/ProfilePage/profile/android/SM_A376E/comparison.png)

- [x] [Профиль с несколькими программами](../test/uikit/figma/pages/ProfilePage/profile_multiple.json) — SM-A376E, 1080 × 3402 px. Доля пикселей с расхождением выше 16 в канале RGB — 3,91% по экрану и 5,90% по блоку программ. [Сравнение блока](../build/uikit-goldens/figma/components/ProfileProgramCard/multiple/android/SM_A376E/comparison.png)

### Разделы профиля и подтверждения

- [ ] [agents](../test/uikit/figma/pages/ProfileSettingsPage/agents.json)
- [x] [Удаление аккаунта](../test/uikit/figma/pages/ProfileSettingsPage/delete.json) — SM-A376E, 1080 × 2341 px, 4,86% пикселей с разницей выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/ProfileSettingsPage/delete/android/SM_A376E/comparison.png) · [Панель — 3,19%](../build/uikit-goldens/figma/components/ProfileConfirmationSheet/delete/android/SM_A376E/comparison.png)
- [x] [Редактирование профиля](../test/uikit/figma/pages/ProfileSettingsPage/edit.json) — SM-A376E, 1080 × 2341 px, 1,43% пикселей с разницей выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/ProfileSettingsPage/edit/android/SM_A376E/comparison.png)
- [x] [Выход из аккаунта](../test/uikit/figma/pages/ProfileSettingsPage/logout.json) — SM-A376E, 1080 × 2341 px, 11,69% пикселей с разницей выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/ProfileSettingsPage/logout/android/SM_A376E/comparison.png) · [Панель — 2,54%](../build/uikit-goldens/figma/components/ProfileConfirmationSheet/logout/android/SM_A376E/comparison.png)
- [ ] [membership](../test/uikit/figma/pages/ProfileSettingsPage/membership.json)
- [x] [Privacy & data](../test/uikit/figma/pages/ProfileSettingsPage/privacy.json) — SM-A376E, 1080 × 2341 px, 1,03% пикселей с разницей выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/ProfileSettingsPage/privacy/android/SM_A376E/comparison.png)
- [ ] [program](../test/uikit/figma/pages/ProfileSettingsPage/program.json)
- [ ] [reminders](../test/uikit/figma/pages/ProfileSettingsPage/reminders.json)
- [x] [Единицы измерения](../test/uikit/figma/pages/ProfileSettingsPage/units.json) — SM-A376E, 1080 × 2341 px, 0,58% пикселей с разницей выше 16 в канале RGB. [Сравнение](../build/uikit-goldens/figma/pages/ProfileSettingsPage/units/android/SM_A376E/comparison.png)

При повторной проверке свечения убраны прямоугольные границы вокруг Leave for now, Start workout и основных кнопок на шагах выбора и подключения тренера. [Сравнение до и после](../build/uikit-goldens/regression/button-glow/before-after.png)

## Второй этап

7 декабря 2026 выполнен [первый проход по производительности для всех пунктов](performance/checklist-2026-12-07.md). Флажки выше отражают статус визуальной сверки.

После визуальной приёмки пройти все экраны на устройстве. Для каждого сценария записать первое открытие и прогретое взаимодействие отдельно, p50/p95 для UI и raster и долю кадров за бюджетом. Для проблемных сценариев сохранить исходный результат, повторить замер после исправления и перепроверить затронутый UI. [Журнал производительности](performance/README.md)
