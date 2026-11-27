# UI-кит и сравнение с Figma

Для создания или подгонки Flutter-компонента по Figma открой проектный skill [`fitai-uikit-goldens`](.agents/skills/fitai-uikit-goldens/SKILL.md). Это относится и к компонентам, которые находятся внутри фич. Правила реализации UI-кита описаны в [`lib/uikit/AGENTS.md`](lib/uikit/AGENTS.md).

Для каждого нового экрана и его компонентов добавляй сценарии по мере реализации. Регрессионный голден сравнивает Flutter-рендер с принятым снимком в фиксированном окружении. Соответствие Figma проверяй по снимку приложения на Android, в дальнейшем также на iOS. Пути к тестам, эталонам и результатам описаны в [README](README.md#local-uikit-screenshot-tests).

Для сравнения устройства с Figma используй снимок устройства в исходном разрешении. Экспортируй макет из Figma в масштабе снимка. После одинаковой обрезки ширина и высота обоих PNG должны совпадать в физических пикселях. При расхождении останови сравнение и проверь масштаб экспорта и границы обрезки. Не подгоняй готовые PNG ресайзом.

Если код экрана или компонента не менялся, его голден-тесты и эталоны не изменяй. Обновляй только сценарии, для которых изменился проверяемый UI.

# Экран или сабфича

При добавлении нового экрана в FitAI следуй этому соглашению. Сначала проверь соседние экраны и компоненты feature: расширяй существующую структуру, не создавай второй DI-компонент или параллельный способ навигации.

## Расположение

Экран внутри существующей фичи размещается в `lib/features/<feature>/<screen>/`. Для экрана `<screen>` создай:

- `<screen>_initial_params.dart`
- `<screen>_presentation_view_state.dart`
- `<screen>_view_model.dart`
- `<screen>_navigator.dart`
- `<screen>_page.dart`

DI-компонент принадлежит верхнеуровневой фиче: `lib/features/<feature>/dependency_injection/feature_component.dart`. Сабфичи этой фичи регистрируются в нём. Не создавай отдельный feature component для каждого экрана.

## Роли файлов

- **InitialParams** — неизменяемые входные параметры экрана. Добавь `fromRouteExtra(Object?)`, который принимает ожидаемый тип и возвращает безопасные значения по умолчанию для отсутствующего или неподходящего `extra`.
- **PresentationViewState** — реализует публичный интерфейс `<Screen>ViewState`, содержащий только поля, нужные UI. Начальное состояние создаётся фабрикой `initial(initialParams, ...)`. Меняй состояние через `copyWith`; сохраняй поля неизменяемыми.
- **ViewModel** — наследуется от `AppCubit<<Screen>ViewState>`. Принимай навигатор и нужные use case/repository через конструктор. Обрабатывай события экрана здесь; не передавай `BuildContext` и не вызывай GoRouter напрямую. Навигацию запускай через feature navigator.
- **Navigator** — предоставляет именованные действия предметной области экрана, например `openDetails(params)`. Использует общий `AppNavigator` и константы маршрутов из `lib/core/navigation/app_routes.dart`.
- **Page** — `StatefulWidget` с `HasInitialParams`; его `State` использует `ViewModelStateMixinAuto<<Screen>ViewState, <Screen>ViewModel, <Screen>Page>`. Строй UI через `stateObserver`, а пользовательские действия направляй в ViewModel.

Не добавляй в ViewState поля, которые UI не читает. Не дублируй состояние, уже доступное через другой объект; производные значения оформляй геттерами.

Для `StreamSubscription` во ViewModel используй общий `SubscriptionsMixin<S>` из `lib/core/utils/mvp_extensions.dart` и регистрируй подписки через `this << subscription`. Миксин отменяет их в `onClose`; не создавай дублирующие миксины и не переопределяй `AppCubit.close()`, который помечен `@nonVirtual`.

## Вызовы use case во ViewModel

- Называй внедрённые use case с суффиксом `UseCase`, например `_logSetUseCase` для `LogWorkoutSetUseCase`.
- Для асинхронного use case, возвращающего `Either<Failure, Result>`, обрабатывай успех и ошибку через `doOn(success: ..., fail: ...)` из `lib/core/utils/either_extensions.dart`.
- Если UI отображает статус асинхронной операции, после `doOn` используй `observeStatusChanges` из `lib/core/utils/bloc_extensions.dart` и обновляй соответствующий `FutureResult` в состоянии через `copyWith`.
- `observeStatusChanges` отслеживает завершение `Future`: `Either` с `Failure` тоже завершает его успешно, поэтому бизнес-ошибку обрабатывай в `doOn(fail: ...)`. Исключения и жизненный цикл ViewModel обрабатывай согласно контексту операции.

## GetIt

Зарегистрируй зависимости сабфичи в компоненте её верхнеуровневой фичи. Используй фабрики, поскольку ViewModel и ViewState создаются с параметрами конкретного экрана:

```dart
getIt
  ..registerFactory<ScreenNavigator>(() => ScreenNavigator(getIt()))
  ..registerFactoryParam<ScreenViewState, ScreenInitialParams, dynamic>(
    (params, _) => ScreenPresentationViewState.initial(params),
  )
  ..registerFactoryParam<ScreenViewModel, ScreenInitialParams, dynamic>(
    (params, _) => ScreenViewModel(getIt(param1: params), getIt()),
  );
```

Подставь реальные зависимости ViewModel в конструктор и регистрации. Следуй принятому в компоненте порядку: навигаторы, состояния, ViewModel. Компонент конфигурируется один раз: регистрируй зависимости напрямую, без проверок `getIt.isRegistered` и условной регистрации.

Если добавляется новая верхнеуровневая фича, импортируй её компонент в `lib/dependency_injection/app_component.dart` и вызови `configureDependencies()`. Для сабфичи существующей фичи достаточно обновить её текущий компонент.

## GoRouter

Для каждого экрана добавь маршрут в `lib/router.dart` и соответствующие `path`/`name` в `lib/core/navigation/app_routes.dart`. В `builder` преобразуй `state.extra` через `InitialParams.fromRouteExtra` и передай параметры странице.

Вызовы `go`, `push` и `pop` из ViewModel/Page запрещены: добавь метод в feature navigator и используй внедрённый `AppNavigator`. Переходы должны передавать типизированные `InitialParams` через `extra`.

## Edge-to-edge, scaffold и app bar

- При создании или переработке экрана используй `UiKitScaffold` из `lib/uikit/components/scaffold/ui_kit_scaffold.dart`. Он размещает body за app bar и передаёт в `bodyBuilder` отступы `insets`; применяй их к тем элементам, которые должны оставаться видимыми, а не обязательно ко всему body. Например, добавь `insets.top` и `insets.bottom` в padding прокручиваемого списка, чтобы контент проходил под панелями, но первый и последний элементы можно было прочитать.
- `insets.top` включает верхний системный отступ и полную `preferredSize.height` app bar, включая его `bottom`. `insets.left` и `insets.right` учитывают боковые системные области. `insets.bottom` содержит нижний отступ, полученный от родительской области, в том числе от общей оболочки с нижней навигацией. Не добавляй эти же отступы повторно через `SafeArea` или `MediaQuery`.
- Если экран передаёт собственный `bottomNavigationBar` в `UiKitScaffold`, scaffold располагает body над этой панелью и передаёт `insets.bottom == 0`. Сама панель отвечает за защиту от системной области, например через `SafeArea`. Если контент намеренно должен рисоваться под локальной нижней панелью, сначала расширь общий scaffold под этот сценарий.
- Для тулбара используй `UiKitAppBar` из `lib/uikit/components/app_bar/ui_kit_app_bar.dart`. `blur: true` включает общую полупрозрачную поверхность `UiKitBlurredSurface`, которая используется и нижним меню; `blur: false` оставляет тулбар без блюра. При прозрачном тулбаре сохраняй `backgroundColor` прозрачным. Для экранов с изображением или видео за тулбаром выбирай вариант по дизайну.
- Для составного тулбара передавай дополнительную часть через `bottom: PreferredSize(...)` с корректной высотой, учитывающей масштаб текста. При необходимости задай `toolbarHeight`; полная высота автоматически попадёт в `insets.top`. Для экрана без кнопки назад передай `showBack: false` и `onBack: null`; остальные действия навигации направляй через ViewModel.
- Не создавай отдельные настройки блюра и подложки для тулбара и нижнего меню. Общий вид меняй в `lib/uikit/components/blur/ui_kit_blurred_surface.dart`.

```dart
UiKitScaffold(
  appBar: UiKitAppBar(
    onBack: viewModel.navigateBack,
    blur: true,
    title: const Text('Заголовок'),
  ),
  bodyBuilder: (context, insets) => ListView(
    padding: EdgeInsets.only(
      left: insets.left + 16,
      top: insets.top + 16,
      right: insets.right + 16,
      bottom: insets.bottom + 16,
    ),
    children: const [/* Содержимое экрана. */],
  ),
)
```

## Границы и зависимости

- Для каждого use case, который может завершиться ошибкой, создавай отдельный тип Failure в собственном файле; не переиспользуй общий Failure фичи. Соглашение и место файла описаны в `README.md`.
- Не добавляй Melos или workspace-пакеты: приложение — один Flutter package.
- Добавляй зависимость в `pubspec.yaml` только когда её использует код; помещай её в подходящую существующую группу.
- Переиспользуй `lib/core` и зависимости текущей фичи. Не копируй утилиты между сабфичами.
- Держи ответственность экранов, ViewModel, навигатора и DI раздельной. Не добавляй абстракции без конкретного второго использования или границы, которую нужно изолировать.
- Сохраняй существующие соглашения импорта и форматирования в соседних файлах.
- Для локальных ресурсов используй сгенерированные ссылки FlutterGen из `lib/gen/assets.gen.dart` (например, `Assets.uikit.iconRest.path`), а не строковые пути в Dart-коде. Новые ресурсы объявляй в `pubspec.yaml`; сгенерированные файлы вручную не редактируй.
- Для отступов не используй `EdgeInsets.fromLTRB`: используй `EdgeInsets.only` с именованными сторонами или `EdgeInsets.symmetric` для одинаковых отступов по оси.
- Для нажатий на элементы внутри панелей обеспечивай видимый splash-эффект по всей ширине элемента и обрезай его по внешним границам и скруглениям панели. Размещай `InkWell` над подходящим `Material`/`Ink`, чтобы фон панели не перекрывал эффект; внутренние отступы контента не должны ограничивать область нажатия.

Для backend-конфигурации используй `ApiEndpoints` из `lib/core/data/api_endpoints.dart`. Выбор стенда передаётся через `APP_ENV` (`development`, `staging`, `production`); API URL задаётся compile-time defines `API_ENDPOINT_DEVELOPMENT`, `API_ENDPOINT_STAGING` и `API_ENDPOINT_PRODUCTION`. Не хардкодь URL в репозиториях или экранах. Регистрируй один экземпляр `ApiEndpoints` в app DI и внедряй его в HTTP-клиент/репозиторий. Не создавай второй источник конфигурации.

Для авторизации используй `AuthRepository` с реализацией `LogtoAuthService` и `AuthInterceptor` из `lib/features/auth`. Токены хранит и обновляет Logto SDK; не добавляй второй механизм хранения или refresh-запрос к backend. Для HTTP API запрашивай access token с `LOGTO_API_RESOURCE`, совпадающим с audience backend. Не печатай токены в логах.

## Завершение задачи

Проверь локальные импорты и регистрацию маршрута/DI вручную. Не запускай сборку, анализатор или тесты, если пользователь не просил проверку. В отчёте перечисли созданные файлы, маршрут и не запущенные проверки.

## Ошибки REST API

- Разбирай HTTP-тело ошибки только в общей data-границе. Предметное поведение определяй по типизированному `code` и проверенным данным `meta`, не по `detail` и не по одному статусу.
- Сохраняй отдельный тип Failure для каждого use case и контекст исходной ошибки. Не передавай DioException или JSON в UI.
- Пользовательские ошибки направляй через общий механизм представления; не создавай альтернативные error sheet, snackbar или dialog и не показывай серверный `detail` либо сырые исключения. Одному сбою соответствует один сигнал. Ожидаемые переходы состояния, например onboarding, не требуют сообщения об ошибке.
- При добавлении кода ошибки опиши пользовательское поведение и добавь тесты, включая неизвестные и некорректные данные.

### Формат Failure для новых и мигрируемых use case

- Для REST-операций общая модель ошибки — `ApiError` из `lib/core/domain/model/api_error.dart`. Общая data-граница и mapper репозитория создают её из ответа API или транспортной ошибки; `DioException` и JSON не должны попадать в domain и UI. Сохраняй `code`, `detail`, `meta` и HTTP-статус, когда они доступны; `detail` не показывай пользователю.
- У каждого use case отдельный `<UseCase>Failure` и `<UseCase>FailureType` в собственном файле `domain/model/failures/`. У Failure неизменяемые поля `type` и `ApiError error`, именованные конструкторы для вариантов и `unknown` как безопасный fallback. При миграции сохраняй ранее существовавшие типизированные варианты и их поведение; не заменяй их на `unknown`.
- Для новых предметных вариантов используй проверенные `code` и `meta`. Не переноси создание пользовательских сообщений в domain: extension или mapper в `presentation/` преобразует Failure в `DisplayableError` через исчерпывающий `switch` по enum без `_`. Новые варианты enum должны вызывать ошибку анализа до обновления mapper. Неизвестные серверные коды допускаются и обрабатываются как `unknown`.
- Отменённый запрос не показывает ошибку. Ошибки показываются через общий presenter, с учётом закрытия экрана и без дублирования сообщений. Для нового варианта Failure добавляй тесты его преобразования и поведения.

## Проверка на личном Android-устройстве

Проверяй рабочие экраны на production backend в profile-сборке. Сохраняй установленное приложение и данные авторизации. Для обновления используй `adb install -r` с тем же application ID и подписью. При несовместимости останови установку. Визуальные сценарии из `integration_test/uikit/` собираются в отдельный пакет `com.fitai.fitai.visualtest`.
