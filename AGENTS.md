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

## Границы и зависимости

- Для каждого use case, который может завершиться ошибкой, создавай отдельный тип Failure в собственном файле; не переиспользуй общий Failure фичи. Соглашение и место файла описаны в `README.md`.
- Не добавляй Melos или workspace-пакеты: приложение — один Flutter package.
- Добавляй зависимость в `pubspec.yaml` только когда её использует код; помещай её в подходящую существующую группу.
- Переиспользуй `lib/core` и зависимости текущей фичи. Не копируй утилиты между сабфичами.
- Держи ответственность экранов, ViewModel, навигатора и DI раздельной. Не добавляй абстракции без конкретного второго использования или границы, которую нужно изолировать.
- Сохраняй существующие соглашения импорта и форматирования в соседних файлах.
- Для локальных ресурсов используй сгенерированные ссылки FlutterGen из `lib/gen/assets.gen.dart` (например, `Assets.uikit.iconRest.path`), а не строковые пути в Dart-коде. Новые ресурсы объявляй в `pubspec.yaml`; сгенерированные файлы вручную не редактируй.
- Для отступов не используй `EdgeInsets.fromLTRB`: используй `EdgeInsets.only` с именованными сторонами или `EdgeInsets.symmetric` для одинаковых отступов по оси.

Для backend-конфигурации используй `ApiEndpoints` из `lib/core/data/api_endpoints.dart`. Выбор стенда передаётся через `APP_ENV` (`development`, `staging`, `production`); API URL задаётся compile-time defines `API_ENDPOINT_DEVELOPMENT`, `API_ENDPOINT_STAGING` и `API_ENDPOINT_PRODUCTION`. Не хардкодь URL в репозиториях или экранах. Регистрируй один экземпляр `ApiEndpoints` в app DI и внедряй его в HTTP-клиент/репозиторий. Не создавай второй источник конфигурации.

Для авторизации используй `AuthRepository` с реализацией `LogtoAuthService` и `AuthInterceptor` из `lib/features/auth`. Токены хранит и обновляет Logto SDK; не добавляй второй механизм хранения или refresh-запрос к backend. Для HTTP API запрашивай access token с `LOGTO_API_RESOURCE`, совпадающим с audience backend. Не печатай токены в логах.

## Завершение задачи

Проверь локальные импорты и регистрацию маршрута/DI вручную. Не запускай сборку, анализатор или тесты, если пользователь не просил проверку. В отчёте перечисли созданные файлы, маршрут и не запущенные проверки.
