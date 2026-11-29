import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/rec_po_rec_app.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/data/memory/memory_app_services.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_screen.dart';
import 'package:rec_po_rec/features/home/home_screen.dart';
import 'package:rec_po_rec/features/onboarding/onboarding_screen.dart';
import 'package:rec_po_rec/features/settings/settings_screen.dart';
import 'package:rec_po_rec/features/stats/stats_screen.dart';

import 'shell_test_support.dart';

Future<void> _pumpApp(WidgetTester tester, AppStore store) {
  usePhoneScreen(tester);

  return tester.pumpWidget(
    RecPoRecApp(store: store, speech: SilentSpeechService()),
  );
}

void main() {
  testWidgets('shows only the background while the data loads', (tester) async {
    final store = AppStore(
      memoryAppServices(words: testWords, categories: testCategories),
    );
    await _pumpApp(tester, store);

    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await store.load();
    await tester.pump();

    expect(find.byType(OnboardingScreen), findsOneWidget);
  });

  testWidgets('after the onboarding shows four tabs, «Учить» first', (
    tester,
  ) async {
    await _pumpApp(tester, await testStore());

    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    for (final label in ['Учить', 'Словарь', 'Статистика', 'Настройки']) {
      expect(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(label),
        ),
        findsOneWidget,
      );
    }
  });

  testWidgets('the navigation bar switches tabs', (tester) async {
    await _pumpApp(tester, await testStore());

    await tester.tap(find.text('Статистика'));
    await tester.pumpAndSettle();
    expect(find.byType(StatsScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    await tester.tap(find.text('Настройки'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);

    await tester.tap(find.text('Словарь'));
    await tester.pumpAndSettle();
    expect(find.byType(DictionaryScreen), findsOneWidget);
  });

  testWidgets('«Изменить» on the home screen opens «Словарь»', (tester) async {
    await _pumpApp(tester, await testStore());

    await tester.tap(find.text('Изменить'));
    await tester.pumpAndSettle();

    expect(find.byType(DictionaryScreen), findsOneWidget);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.selectedIndex, 1);
  });

  testWidgets('system back on another tab returns to «Учить»', (tester) async {
    await _pumpApp(tester, await testStore());
    await tester.tap(find.text('Статистика'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(StatsScreen), findsNothing);
  });
}
