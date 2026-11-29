import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/grade_buttons.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';

import 'pump_themed.dart';

Finder _button(String label) => find.widgetWithText(FilledButton, label);

FilledButton _widget(WidgetTester tester, String label) =>
    tester.widget<FilledButton>(_button(label));

/// Background of the button labelled [label] when it can be pressed.
Color? _background(WidgetTester tester, String label) =>
    _widget(tester, label).style?.backgroundColor?.resolve({});

BorderSide? _border(WidgetTester tester, String label) =>
    _widget(tester, label).style?.side?.resolve({});

void main() {
  group('GradeButtons', () {
    testWidgets('reports the side of the pressed button', (tester) async {
      final pressed = <SwipeSide>[];
      await pumpThemed(
        tester,
        GradeButtons(
          leftLabel: 'Уже знаю',
          rightLabel: 'Начать учить',
          onPressed: pressed.add,
          caption: 'или смахните карточку',
        ),
      );

      await tester.tap(find.text('Начать учить'));
      await tester.tap(find.text('Уже знаю'));

      expect(pressed, [SwipeSide.right, SwipeSide.left]);
      expect(find.text('или смахните карточку'), findsOneWidget);
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      expect(find.byIcon(Icons.arrow_forward), findsOneWidget);
    });

    testWidgets('each side takes the color of its meaning', (tester) async {
      await pumpThemed(
        tester,
        GradeButtons(
          leftLabel: 'Вспомнил',
          rightLabel: 'Не вспомнил',
          onPressed: (_) {},
        ),
      );

      expect(_background(tester, 'Вспомнил'), AppPalette.light.knowContainer);
      expect(
        _background(tester, 'Не вспомнил'),
        AppPalette.light.dontKnowContainer,
      );
    });

    testWidgets('inverted swipes put «знаю» on the right', (tester) async {
      await pumpThemed(
        tester,
        GradeButtons(
          leftLabel: 'Не вспомнил',
          rightLabel: 'Вспомнил',
          inverted: true,
          onPressed: (_) {},
        ),
      );

      expect(_background(tester, 'Вспомнил'), AppPalette.light.knowContainer);
      expect(
        _background(tester, 'Не вспомнил'),
        AppPalette.light.dontKnowContainer,
      );
    });

    testWidgets('without a callback both are inactive', (tester) async {
      await pumpThemed(
        tester,
        const GradeButtons(
          leftLabel: 'Вспомнил',
          rightLabel: 'Не вспомнил',
          onPressed: null,
          caption: 'Сначала ответьте — потом оцените',
        ),
      );

      expect(_widget(tester, 'Вспомнил').onPressed, isNull);
      expect(_widget(tester, 'Не вспомнил').onPressed, isNull);
    });

    testWidgets('advice frames «не знаю»', (tester) async {
      await pumpThemed(
        tester,
        GradeButtons(
          leftLabel: 'Запомнил',
          rightLabel: 'Показать ещё',
          onPressed: (_) {},
          mode: GradeButtonsMode.adviseDontKnow,
        ),
      );

      expect(_border(tester, 'Показать ещё')?.width, 2);
      expect(_border(tester, 'Запомнил'), isNull);
      expect(_widget(tester, 'Показать ещё').onPressed, isNotNull);
    });

    testWidgets('a locked «знаю» shows a lock and cannot be pressed', (
      tester,
    ) async {
      final pressed = <SwipeSide>[];
      await pumpThemed(
        tester,
        GradeButtons(
          leftLabel: 'Уже знаю',
          rightLabel: 'Начать учить',
          onPressed: pressed.add,
          mode: GradeButtonsMode.lockKnow,
        ),
      );

      expect(find.byIcon(Icons.lock_outline), findsOneWidget);
      expect(_widget(tester, 'Уже знаю').onPressed, isNull);
      await tester.tap(find.text('Начать учить'));
      expect(pressed, [SwipeSide.right]);
    });

    testWidgets('buttons are 56 tall', (tester) async {
      await pumpThemed(
        tester,
        GradeButtons(
          leftLabel: 'Уже знаю',
          rightLabel: 'Начать учить',
          onPressed: (_) {},
        ),
      );

      expect(tester.getSize(_button('Уже знаю')).height, 56);
    });
  });
}
