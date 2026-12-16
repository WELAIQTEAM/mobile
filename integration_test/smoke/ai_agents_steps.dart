import 'package:fitai/core/dependency_injection/get_it.dart';
import 'package:fitai/features/home/data/home_reads.dart';
import 'package:fitai/features/home/home/home_page.dart';
import 'package:fitai/uikit/components/button/ui_kit_button.dart';
import 'package:fitai/uikit/components/button/ui_kit_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixture.dart';
import 'workout_steps.dart';

class AiAgentsSteps {
  AiAgentsSteps(this.ui, this.fixture);

  final WorkoutSteps ui;
  final WorkoutFixture fixture;
  WidgetTester get tester => ui.tester;

  Map<String, Future<void> Function()> get connect => {
    'я открыл AI agents без подключений': empty,
    'я проверяю Share для Another AI agent и возвращаюсь': share,
    'я выбираю Grok и копирую промпт для существующего аккаунта': setup,
    'я возвращаюсь после подключения Grok': resume,
    'открыта карточка Grok без программ и Disconnect недоступен': noPrograms,
    'для новой программы с целью Mobility копируется промпт Grok': create,
  };

  Map<String, Future<void> Function()> get programs => {
    'я открыл AI agents с двумя клиентами ChatGPT и одним Claude': connected,
    'я выбираю ChatGPT': () => ui.tap(find.text('ChatGPT')),
    'видны только его программы, активная перед черновиком': list,
    'в черновике видны исходный запрос и изменение от Claude': details,
    'Ask for changes копирует название, ID и запрос уточнений через MCP': ask,
    'Open program показывает черновик в Workout без активации': open,
    'после повторного входа в AI agents карточка ChatGPT снова открывается': reopen,
  };

  Future<void> visible(String text) => ui.until(text, () => find.text(text).evaluate().isNotEmpty);
  Future<void> back() => ui.tap(find.byWidgetPredicate((w) => w is UiKitIconButton && w.label == 'Back'));

  Future<void> copy(List<String> fragments) async {
    final button = ui.button('Copy prompt');
    await ui.until('Copy prompt', () => button.evaluate().isNotEmpty);
    await Scrollable.ensureVisible(tester.element(button), alignment: .5);
    await tester.pump();
    // Keep the phone's clipboard untouched. Never log prompt text.
    final messenger = tester.binding.defaultBinaryMessenger;
    String? copied;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = call.arguments['text'] as String;
      return null;
    });
    try {
      await ui.tap(button);
      await visible('COPIED');
      for (final fragment in fragments) {
        expect(copied, contains(fragment));
      }
      ui.record('copied', true);
    } finally {
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    }
  }

  Future<void> empty() async {
    await ui.tab('AI agents');
    await visible('CHOOSE YOUR ASSISTANT');
    expect(find.text('Connect to use as your coach'), findsNothing);
    expect(find.text('Any assistant that supports MCP'), findsOneWidget);
    expect(ui.button('Connect'), findsNWidgets(4));
    for (final name in ['ChatGPT', 'Claude', 'Gemini', 'Grok', 'Another AI agent']) {
      expect(find.text(name), findsOneWidget);
    }
  }

  Future<void> share() async {
    await ui.tap(find.text('Another AI agent'));
    expect(ui.button('Share prompt'), findsOneWidget);
    await back();
    await visible('CHOOSE YOUR ASSISTANT');
  }

  Future<void> setup() async {
    await ui.tap(find.text('Grok'));
    expect(ui.button('Open Grok'), findsOneWidget);
    await copy(['existing account', 'welaiq-mcp', 'without creating']);
    await visible('COPY PROMPT');
  }

  Future<void> resume() async {
    final transition = tester.binding.handleAppLifecycleStateChanged;
    transition(AppLifecycleState.inactive);
    transition(AppLifecycleState.hidden);
    transition(AppLifecycleState.paused);
    fixture.providers!.add('grok');
    transition(AppLifecycleState.hidden);
    transition(AppLifecycleState.inactive);
    transition(AppLifecycleState.resumed);
    await visible('GROK');
  }

  Future<void> noPrograms() async {
    await visible('NO PROGRAMS YET');
    expect(
      find.byWidgetPredicate((w) => w is UiKitButton && w.label == 'Disconnect Grok' && w.onPressed == null),
      findsOneWidget,
    );
  }

  Future<void> create() async {
    await ui.tap(ui.button('New program with Grok'));
    await ui.tap(find.text('Mobility'));
    expect(ui.button('Open Grok'), findsOneWidget);
    await copy(['Grok', 'mobility', 'welaiq-mcp']);
    readOnly();
  }

  Future<void> connected() async {
    await ui.tab('AI agents');
    await visible('CONNECTED');
    expect(find.text('ChatGPT'), findsOneWidget);
    expect(find.text('Claude'), findsOneWidget);
    expect(find.text('1 active · 2 programs', findRichText: true), findsOneWidget);
  }

  Future<void> list() async {
    await visible('STARTER');
    expect(tester.getTopLeft(find.text('SMOKE')).dy, lessThan(tester.getTopLeft(find.text('STARTER')).dy));
    expect(find.text('ACTIVE'), findsOneWidget);
    expect(find.text('DRAFT'), findsOneWidget);
    expect(find.text('FOREIGN'), findsNothing);
    expect(find.text('LEGACY'), findsNothing);
    expect(find.text('“Build strength”'), findsOneWidget);
    expect(
      fixture.requests.any((r) => r.path == '/api/v1/programs' && r.queryParameters['created_by'] == 'chatgpt'),
      isTrue,
    );
    expect(fixture.requests.where((r) => r.path == '/api/v1/programs/draft-42'), isEmpty);
  }

  Future<void> details() async {
    await ui.tap(find.text('STARTER'));
    await visible('Reduced load');
    expect(find.text('“Build strength at home”'), findsOneWidget);
    expect(find.text('“Use less weight”'), findsOneWidget);
    expect(find.text('OCT 13 · CLAUDE'), findsOneWidget);
    expect(find.text('min'), findsNothing);
  }

  Future<void> ask() async {
    await ui.tap(ui.button('Ask ChatGPT for changes'));
    expect(ui.button('Open ChatGPT'), findsOneWidget);
    await copy(['Starter', 'draft-42', 'welaiq-mcp', 'Ask me what I want to change']);
    await back();
  }

  Future<void> open() async {
    await ui.tap(ui.button('Open program'));
    await ui.until('Workout', () => find.byType(HomePage).evaluate().isNotEmpty);
    await visible('STARTER');
    final reads = getIt<HomeReadSession>().reads;
    expect(reads.selectedProgramId, 'draft-42');
    expect(reads.program?.status, 'draft');
    ui.record('selected', reads.selectedProgramId);
    readOnly();
  }

  Future<void> reopen() async {
    await connected();
    await ui.tap(find.text('ChatGPT'));
    await visible('STARTER');
    expect(find.text('SMOKE'), findsOneWidget);
    readOnly();
  }

  void readOnly() {
    expect(fixture.requests.every((request) => request.method == 'GET'), isTrue);
  }
}
