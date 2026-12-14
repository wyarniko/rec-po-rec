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
import 'package:rec_po_rec/features/shell/glass_tab_bar.dart';
import 'package:rec_po_rec/features/shell/screen_title.dart';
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
    expect(find.byType(GlassTabBar), findsNothing);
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
          of: find.byType(GlassTabBar),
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

  testWidgets('the categories line on the home screen opens «Словарь»', (
    tester,
  ) async {
    await _pumpApp(tester, await testStore());

    await tester.ensureVisible(find.text('Учу из категорий · 3 слова'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Учу из категорий · 3 слова'));
    await tester.pumpAndSettle();

    expect(find.byType(DictionaryScreen), findsOneWidget);
    final bar = tester.widget<GlassTabBar>(find.byType(GlassTabBar));
    expect(bar.selectedIndex, 1);
  });

  testWidgets('tab headings share one bar', (tester) async {
    await _pumpApp(tester, await testStore());

    for (final (tab, title) in [
      ('Статистика', 'Статистика'),
      ('Настройки', 'Настройки'),
    ]) {
      await tester.tap(
        find.descendant(of: find.byType(GlassTabBar), matching: find.text(tab)),
      );
      await tester.pumpAndSettle();
      final heading = find.widgetWithText(ScreenTitle, title);
      expect(heading, findsOneWidget, reason: title);
      expect(tester.getSize(heading).height, ScreenTitle.height);
    }
  });

  testWidgets('a heading keeps room for its actions', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ScreenTitle(
            'Словарь',
            trailing: IconButton(
              onPressed: () {},
              icon: const Icon(Icons.more_vert),
              tooltip: 'Ещё',
            ),
          ),
        ),
      ),
    );

    expect(find.byTooltip('Ещё'), findsOneWidget);
    expect(
      tester.getTopLeft(find.byTooltip('Ещё')).dx,
      greaterThan(tester.getTopRight(find.text('Словарь')).dx),
    );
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
