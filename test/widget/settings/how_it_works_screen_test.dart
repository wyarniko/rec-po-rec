import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/settings/how_it_works_screen.dart';
import 'package:rec_po_rec/features/shell/numbered_step.dart';

import '../shell/shell_test_support.dart';

Future<void> _scrollTo(WidgetTester tester, Finder finder) =>
    tester.scrollUntilVisible(finder, 200);

void main() {
  testWidgets('walks a word from selection to mastered', (tester) async {
    await pumpScreen(
      tester,
      await testStore(
        settings: const AppSettings(
          onboardingCompleted: true,
          masteryThresholdDays: 90,
        ),
      ),
      const HowItWorksScreen(),
    );

    expect(find.widgetWithText(AppBar, 'Как это работает'), findsOneWidget);
    for (final step in ['Отбор', 'Заучивание', 'Повторение', 'Освоено']) {
      final found = find.widgetWithText(NumberedStep, step);
      await _scrollTo(tester, found);
      expect(found, findsOneWidget, reason: step);
    }
    expect(find.textContaining('Когда набралось 5 слов'), findsOneWidget);
    expect(find.textContaining('пауза дошла до 90 дней'), findsOneWidget);
  });

  testWidgets('a false friend is shown with its Serbian word in Lora', (
    tester,
  ) async {
    await pumpScreen(tester, await testStore(), const HowItWorksScreen());
    final note = find.textContaining('Ложный друг', findRichText: true);

    await _scrollTo(tester, note);

    final text = tester.widget<RichText>(note);
    final spans = <TextSpan>[];
    text.text.visitChildren((span) {
      if (span is TextSpan && span.text == 'ponos') spans.add(span);

      return true;
    });
    expect(spans.single.style?.fontFamily, AppTheme.serbianFontFamily);
  });

  testWidgets('gestures follow the side of «знаю» from the settings', (
    tester,
  ) async {
    await pumpScreen(tester, await testStore(), const HowItWorksScreen());
    final left = find.textContaining('Смахните карточку влево — «знаю»');

    await _scrollTo(tester, left);

    expect(left, findsOneWidget);
    expect(find.text('← Уже знаю'), findsOneWidget);
    expect(find.text('Начать учить →'), findsOneWidget);
    expect(find.textContaining('нажмите «Отменить»'), findsOneWidget);
  });

  testWidgets('inverted swipes put «знаю» on the right', (tester) async {
    await pumpScreen(
      tester,
      await testStore(
        settings: const AppSettings(
          onboardingCompleted: true,
          invertSwipes: true,
        ),
      ),
      const HowItWorksScreen(),
    );
    final right = find.textContaining('Смахните карточку вправо — «знаю»');

    await _scrollTo(tester, right);

    expect(right, findsOneWidget);
    expect(find.text('Уже знаю →'), findsOneWidget);
    expect(find.text('← Начать учить'), findsOneWidget);
  });

  testWidgets('explains the daily goal and the streak', (tester) async {
    await pumpScreen(
      tester,
      await testStore(
        settings: const AppSettings(onboardingCompleted: true, dailyGoal: 15),
      ),
      const HowItWorksScreen(),
    );
    final goal = find.textContaining('сейчас 15 новых слов');

    await _scrollTo(tester, goal);
    expect(goal, findsOneWidget);
    await _scrollTo(tester, find.textContaining('Серия — сколько дней'));
    expect(find.textContaining('Пролистать» не считаются'), findsOneWidget);
  });

  testWidgets('opens from a route helper', (tester) async {
    await pumpScreen(
      tester,
      await testStore(),
      Builder(
        builder: (context) => TextButton(
          onPressed: () => openHowItWorks(context),
          child: const Text('open'),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.byType(HowItWorksScreen), findsOneWidget);
  });
}
