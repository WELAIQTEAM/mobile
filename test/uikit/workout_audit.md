# Тренировка и обзор программы

Сверка проведена с текущей страницей Flows, узел `708:88502`, при DPR 1 и ширине 393 px. Для длинного обзора и развёрнутого списка сохранена полная высота Figma. В таблице «Контроль» показывает число строго изменившихся пикселей относительно закреплённого плоского Flutter-снимка. Допуск для пары Flutter/Figma составляет 10% включительно по max premultiplied RGBA >2. Строгая регрессия проверяется независимо с нулевым допуском. [Общий реестр](.goldens/audit/screens.md) · [поиск и метрики всех видимых слоёв](.goldens/audit/layers.html) · [самостоятельные компоненты](.goldens/audit/components.md).

| Figma | Состояние | Flutter-сценарий | Оформление | Плоский | Контроль, px |
|---|---|---|---:|---:|---:|
| `518:5716` | Обзор, запланирована | [`overview_route_scheduled`](.goldens/pages/WorkoutOverviewPage/overview_route_scheduled_comparison.png) | 11.7600% | [8.6106%](.goldens/pages/WorkoutOverviewPage/overview_route_scheduled_flat_comparison.png) | 3023 |
| `518:5780` | Обзор, действия упражнения | [`overview_route_actions`](.goldens/pages/WorkoutOverviewPage/overview_route_actions_comparison.png) | 27.0025% | [22.1840%](.goldens/pages/WorkoutOverviewPage/overview_route_actions_flat_comparison.png) | 6594 |
| `518:6249` | Список, раскрытая шапка | [`workout_styled`](.goldens/pages/WorkoutListView/workout_styled_comparison.png) | 6.8086% | [5.6145%](.goldens/pages/WorkoutListView/workout_flat_comparison.png) | 0 |
| `552:9365` | Список, компактная шапка | [`active_scrolled_full`](.goldens/pages/WorkoutListView/active_scrolled_full_comparison.png) | 6.7555% | [5.0690%](.goldens/pages/WorkoutListView/active_scrolled_full_flat_comparison.png) | 0 |
| `679:49088` | Список, вариант Flows | [`list_duplicate`](.goldens/pages/WorkoutListView/list_duplicate_comparison.png) | 6.7555% | [5.0690%](.goldens/pages/WorkoutListView/list_duplicate_flat_comparison.png) | 0 |
| `687:23310` | Подтверждение поверх списка | [`list_finish`](.goldens/pages/WorkoutListView/list_finish_comparison.png) | 9.4246% | [6.9240%](.goldens/pages/WorkoutListView/list_finish_flat_comparison.png) | 154338 |
| `562:9961` | Таймер отдыха | [`rest_screen_full`](.goldens/pages/WorkoutRestView/rest_screen_full_comparison.png) | 9.9123% | [9.4658%](.goldens/pages/WorkoutRestView/rest_screen_full_flat_comparison.png) | 196 |
| `573:10188` | Видео, карточка подхода | [`video_workout_full`](.goldens/pages/WorkoutVideoView/video_workout_full_comparison.png) | 5.0404% | [4.8612%](.goldens/pages/WorkoutVideoView/video_workout_full_flat_comparison.png) | 255 |
| `679:44131` | Видео, вариант Flows | [`video_duplicate`](.goldens/pages/WorkoutVideoView/video_duplicate_comparison.png) | 5.0410% | [4.8612%](.goldens/pages/WorkoutVideoView/video_duplicate_flat_comparison.png) | 255 |
| `679:49884` | Подтверждение поверх видео | [`video_finish`](.goldens/pages/WorkoutVideoView/video_finish_comparison.png) | 12.5085% | [8.7804%](.goldens/pages/WorkoutVideoView/video_finish_flat_comparison.png) | 160872 |
| `532:7615` | Журнал поверх видео | [`workout_journal_full`](.goldens/pages/WorkoutVideoView/workout_journal_full_comparison.png) | 7.1124% | [5.9850%](.goldens/pages/WorkoutVideoView/workout_journal_full_flat_comparison.png) | 0 |
| `526:19384` | Журнал поверх видео, прокрутка | [`workout_journal_scrolled_full`](.goldens/pages/WorkoutVideoView/workout_journal_scrolled_full_comparison.png) | 7.2035% | [5.3035%](.goldens/pages/WorkoutVideoView/workout_journal_scrolled_full_flat_comparison.png) | 0 |

## Изменения и повторные замеры

- Компактная шапка `552:9661`, 393×97 px. Направление градиента по ручкам Figma имеет коэффициенты 0,8/0,6. Ошибка области упала с 25,3850% до 5,3855%, всего `552:9365` с 10,4257% до 6,7555%. Для других потребителей сохранены прежние коэффициенты. У `518:6249` строгий контроль совпадает.
- Досрочное завершение из меню прежде сразу открывало итог, пропуская оба действия подтверждения. Новая панель показывает количество оставшихся подходов по сохранённой тренировке и позволяет вернуться к ней. Тест ViewModel проверяет отмену, завершение и ожидание записи. Первые полноэкранные измерения реализованной панели составили 15,3460% поверх списка и 18,8686% поверх видео. После подгонки блюра, клипа, типографики и перехода на настоящий плеер итог составляет 9,4246% и 12,5085%. Исходное состояние без панели не имело сопоставимой пары.
- `UiKitModalBottomSheet` использует sigma 3,25. Две пары «до открытия / поверх того же фона» дали эффективную sigma Figma около 3,35 и Flutter около 4,15 при прежнем параметре 4. На фиксированном композиционном примере действий упражнения ошибка уменьшилась с 28,9139% до 24,9728% в оформленном кадре и с 25,0108% до 20,7478% в плоском. Актуальный основной замер в таблице использует `WorkoutOverviewPage`.
- Заголовок обзора теперь показывает «With equipment» при наличии заданных внешних весов. В суперсете число одинаковых раундов выводится один раз, детали неодинаковых подходов сохраняются. До удаления повторной подписи сравнение маршрута после исправления чипа давало 11,8951% / 8,7447%. Финальный замер дал 11,7600% / 8,6106%. Дата, длительность и количество упражнений берутся из состояния. Figma указывает 8 упражнений, в изображённом списке их 7. Источник данных не содержит номера недели программы и ожидаемой длительности в таком представлении. Дополнительный сценарий `overview_screen_full` с заданными реквизитами заголовка дал 10,8855% / 7,9791%.

## Оставшиеся расхождения

- `518:5780`, описание `518:5798` в области (16,336), 361×48. Выше допуска 14 366 px (82,91%). В маршруте описание начинается на y=320, как и в исходном раскрытом экране. Фон под панелью имеет иное расположение частей заголовка. Самостоятельные области `sheet_exercise` и `sheet_actions` дают 17,78% и 18,69%.
- В таймере отдыха надписи `562:10045` и `562:10046` размером 179×18 и 180×15 имеют соответственно 1 347 и 936 px с Δ>2 (41,81% и 34,67%). В подтверждении область 335×36 с текстом пояснения даёт 2 835 px на списке (`687:22880`) и 2 999 px на видео (`679:49972`), 23,51% и 24,87%. Остальные слои и точные координаты доступны в общем HTML.
- Архивные `overview_button` и `active_button` дают 98,76% и 97,93%. В PNG сохранена другая палитра кнопок. Сценарии раскрытого списка, таймера и видео используют актуальные эталоны Flows. Дополнительные проблемные образцы включают `overview_stages` (15,29%), `overview_chips` (18,93%), `exercise_sheet` (21,37%), `video_header` (20,59%), `video_dock` (15,21%) и `rest_next` (26,09%).
- В таблице ненулевой строгий контроль остаётся открытой проверкой. Ранее существующий контроль `518:6249` сохранён. Новые `*_flat_regression.png` явно зафиксированы при первом плоском замере, для компактной шапки и подтверждения уже после первоначальной реализации. Более поздние изменения реального видеосостояния, отрисовки статус-бара под модальным барьером, типографики, чипов и группировки подходов отражены в строгом сравнении. Автоматической перезаписи контролей нет.

## Состояния без самостоятельного эталона

Поиск выполнен на странице Flows, в узле `708:88502`, соседних кадрах тренировки, локальном каталоге страниц и архиве компонентов. Старые проработки `529:8011` и `533:7935` не участвуют в приёмке Flows. Состояния ниже сняты с настоящих виджетов. Воспроизведение медиа в golden подменяет платформенный декодер на детерминированный видеокадр. Плеер, оверлеи, прокручиваемый журнал и кнопки остаются production-виджетами. Нативная клавиатура и ошибки реального декодера в офлайн-среде golden не воспроизводились.

| Маршрут | Снятые состояния без Figma | Flutter-файлы |
|---|---|---|
| Обзор | Загрузка, ошибка, пустой, запуск, продолжение, детали | [`overview_route_{loading,error,empty,starting,continue,details}_flutter.png`](.goldens/pages/WorkoutOverviewPage/) |
| Подбор упражнения | Загрузка, ошибка поиска, пустая выдача, результаты, пагинация | [`overview_route_picker_{loading,error,empty,results,pagination}_flutter.png`](.goldens/pages/WorkoutOverviewPage/) |
| Видео | Техника, отсутствующее медиа | [`video_route_{technique,no_media}_flutter.png`](.goldens/pages/WorkoutVideoView/) |
| Таймер отдыха | Следующий подход, следующее упражнение, завершение, повтор после ошибки | [`video_route_rest_{next_set,next_exercise,finish,retry}_flutter.png`](.goldens/pages/WorkoutRestView/) |

## Повторный запуск из корня репозитория

```sh
fvm flutter test --no-pub --dart-define=UIKIT_GOLDENS=true test/uikit/active_workout_golden_test.dart test/uikit/video_workout_golden_test.dart test/uikit/workout_components_golden_test.dart test/uikit/workout_route_states_golden_test.dart
fvm flutter test --no-pub test/features/workouts/workout_rest_next_test.dart
fvm flutter test --no-pub --dart-define=UIKIT_GOLDENS=true --update-goldens test/uikit/workout_route_states_golden_test.dart
python3 tool/screen_audit.py
make workout-screen-audit
```

Третья команда обновляет только текущие Flutter-снимки и включает сценарии без Figma. Для сравнения с порогом используется первая команда. Ненулевое завершение ожидается для перечисленных расхождений. При плоском захвате оформительские заливки заменены на обеих сторонах. Границы проверяются для видимых потомков Figma и содержимого Flutter. Figma-копии удалены после экспорта. Вычисления слоёв используют общие кадры без отдельных PNG для каждого потомка.
