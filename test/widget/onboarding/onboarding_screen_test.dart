import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/rec_po_rec_app.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/home/home_screen.dart';

import '../shell/shell_test_support.dart';

Future<AppStore> _pumpFirstLaunch(WidgetTester tester) async {
  final store = await testStore(settings: const AppSettings());
  usePhoneScreen(tester);
  await tester.pumpWidget(
    RecPoRecApp(store: store, speech: SilentSpeechService()),
  );

  return store;
}

Future<void> _tap(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

FilledButton _button(WidgetTester tester, String label) =>
    tester.widget<FilledButton>(find.widgetWithText(FilledButton, label));

void main() {
  testWidgets('three steps save the script, categories and goal', (
    tester,
  ) async {
    final store = await _pumpFirstLaunch(tester);

    expect(find.text('1 из 3'), findsOneWidget);
    expect(find.byTooltip('Назад'), findsNothing);
    await _tap(tester, 'Только кириллица');
    await _tap(tester, 'Дальше');

    expect(find.text('2 из 3'), findsOneWidget);
    await _tap(tester, 'Ложные друзья');
    await _tap(tester, 'Приветствия и вежливость');
    await _tap(tester, 'Дальше · 5 слов');

    expect(find.text('3 из 3'), findsOneWidget);
    await _tap(tester, 'С запасом');
    await _tap(tester, 'Начать');

    final expected = {'first-words', 'false-friends'};
    for (final settings in [
      store.settings,
      await store.services.settings.load(),
    ]) {
      expect(settings.onboardingCompleted, isTrue);
      expect(settings.script, ScriptMode.cyrillicOnly);
      expect(settings.selectedCategoryIds, expected);
      expect(settings.dailyGoal, 20);
    }
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the defaults: both scripts, first categories, 10 a day', (
    tester,
  ) async {
    final store = await _pumpFirstLaunch(tester);

    expect(find.text('Советуем'), findsOneWidget);
    await _tap(tester, 'Дальше');
    expect(find.text('Дальше · 3 слова'), findsOneWidget);
    await _tap(tester, 'Дальше · 3 слова');
    expect(find.text('6 слов — примерно за 2 дня'), findsOneWidget);
    await _tap(tester, 'Начать');

    expect(store.settings.script, ScriptMode.both);
    expect(store.settings.selectedCategoryIds, {'first-words', 'greetings'});
    expect(store.settings.dailyGoal, 10);
    expect(store.settings.notificationsAsked, isFalse);
  });

  testWidgets('the categories step lists categories from simple to hard', (
    tester,
  ) async {
    await _pumpFirstLaunch(tester);
    await _tap(tester, 'Дальше');

    final first = tester.getTopLeft(find.text('Первые слова')).dy;
    final greetings = tester.getTopLeft(find.text('Приветствия и вежливость'));
    final falseFriends = tester.getTopLeft(find.text('Ложные друзья'));
    expect(first, lessThan(greetings.dy));
    expect(greetings.dy, lessThan(falseFriends.dy));
    expect(find.text('2 слова'), findsOneWidget);
    expect(find.text('3 слова'), findsOneWidget);
    expect(find.textContaining('Весь словарь — 6 слов'), findsOneWidget);
  });

  testWidgets('«Дальше» waits for at least one category', (tester) async {
    await _pumpFirstLaunch(tester);
    await _tap(tester, 'Дальше');

    await _tap(tester, 'Первые слова');
    await _tap(tester, 'Приветствия и вежливость');

    expect(_button(tester, 'Дальше').onPressed, isNull);
  });

  testWidgets('«Назад» and system back return a step with the choice kept', (
    tester,
  ) async {
    await _pumpFirstLaunch(tester);
    await _tap(tester, 'Только латиница');
    await _tap(tester, 'Дальше');
    await _tap(tester, 'Дальше · 3 слова');

    await tester.tap(find.byTooltip('Назад'));
    await tester.pumpAndSettle();
    expect(find.text('2 из 3'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('1 из 3'), findsOneWidget);
    final radio = tester.widget<RadioGroup<ScriptMode>>(
      find.byType(RadioGroup<ScriptMode>),
    );
    expect(radio.groupValue, ScriptMode.latinOnly);
  });
}
