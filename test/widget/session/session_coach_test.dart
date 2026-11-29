import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/session/swipe_coach.dart';

import 'session_test_support.dart';

void main() {
  final firstTime = latinSettings.copyWith(gestureHintShown: false);

  group('Hint about swipes', () {
    testWidgets('shows on the first card once, until «Понятно»', (
      tester,
    ) async {
      final store = await pumpSession(tester, settings: firstTime);

      expect(find.byType(SwipeCoach), findsOneWidget);
      expect(find.text('Как отбирать слова'), findsOneWidget);
      expect(find.text('Уже знаю — влево'), findsOneWidget);
      expect(find.text('Начать учить — вправо'), findsOneWidget);
      expect(find.text('Кнопки дублируют свайпы'), findsOneWidget);

      await tester.tap(find.text('Понятно'));
      await tester.pumpAndSettle();

      expect(find.byType(SwipeCoach), findsNothing);
      expect(store.settings.gestureHintShown, isTrue);

      await grade(tester, 'Начать учить');
      expect(store.stateOf('voda'), LearningState.learning);

      await tester.tap(find.byTooltip('Закончить занятие'));
      await tester.pumpAndSettle();
      await tester.tap(launcher);
      await tester.pumpAndSettle();
      expect(find.byType(SwipeCoach), findsNothing);
    });

    testWidgets('keeps the card from being graded while it is up', (
      tester,
    ) async {
      final store = await pumpSession(tester, settings: firstTime);

      await tester.tap(find.text('voda').first, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(store.log, isEmpty);
      expect(find.text('вода'), findsNothing);
    });

    testWidgets('names the sides as the settings place them', (tester) async {
      await pumpSession(
        tester,
        settings: firstTime.copyWith(invertSwipes: true),
      );

      expect(find.text('Уже знаю — вправо'), findsOneWidget);
      expect(find.text('Начать учить — влево'), findsOneWidget);
    });

    testWidgets('explains learning grades on a learning card', (tester) async {
      await pumpSession(
        tester,
        settings: firstTime,
        progress: [learning(voda)],
        words: const [voda],
      );

      expect(find.text('Как заучивать слова'), findsOneWidget);
      expect(find.text('Запомнил — влево'), findsOneWidget);
      expect(
        find.textContaining('Сначала ответьте или откройте карточку'),
        findsOneWidget,
      );
    });
  });
}
