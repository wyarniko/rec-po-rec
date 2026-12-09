import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/rec_po_rec_app.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/data/app_services_factory.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/session/session_screen.dart';

/// One portion of «Первые слова» through selection and learning, on the
/// real databases and the shipped dictionary. Onboarding is skipped by
/// settings written before the start; progress of earlier runs is wiped.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a portion goes through selection and learning', (tester) async {
    final store = await _freshStore();
    await tester.pumpWidget(
      RecPoRecApp(store: store, speech: SilentSpeechService()),
    );
    await tester.pumpAndSettle();
    final candidates = [for (final word in store.newCandidates()) word.id];
    expect(candidates, isNotEmpty);

    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(
            builder: (context) =>
                const SessionScreen(mode: SessionMode.newWords),
          ),
        );
    await tester.pumpAndSettle();
    expect(find.textContaining('Отбор: выберите'), findsOneWidget);

    // «Начать учить» for one portion, by swipe and by button, until
    // learning starts.
    var selected = 0;
    while (_selecting() && selected < 10) {
      if (selected.isEven) {
        await _swipe(tester, SwipeSide.right);
      } else {
        await tester.tap(find.widgetWithText(FilledButton, 'Начать учить'));
        await tester.pumpAndSettle();
      }
      selected += 1;
    }
    // The whole daily goal is one portion.
    expect(selected, greaterThanOrEqualTo(_settings.dailyGoal));
    expect(find.textContaining('Заучивание: запомнено 0'), findsOneWidget);

    // «Показать ответ» when the card is closed, then «Запомнил», until the
    // goal is reached. The answer mode is remembered, so later
    // cards may open already revealed.
    for (var step = 0; step < 30 && !_portionDone(); step++) {
      final reveal = find.text('Показать ответ').hitTestable();
      if (reveal.evaluate().isNotEmpty) {
        await tester.tap(reveal.first);
        await tester.pumpAndSettle();
      }
      await _swipe(tester, SwipeSide.left);
    }

    expect(_portionDone(), isTrue);
    for (final id in candidates.take(selected)) {
      expect(store.stateOf(id), LearningState.reviewing, reason: id);
    }
  });
}

bool _selecting() =>
    find.textContaining('Отбор: выберите').evaluate().isNotEmpty;

/// The portion is memorized: «цель дня выполнена», the next portion's
/// selection or the end of the new words is on screen.
bool _portionDone() =>
    find.text('Цель дня выполнена').evaluate().isNotEmpty ||
    _selecting() ||
    find.text('Новых слов нет').evaluate().isNotEmpty;

const _settings = AppSettings(
  selectedCategoryIds: {'first-words'},
  dailyGoal: 6,
  onboardingCompleted: true,
  gestureHintShown: true,
);

/// A store on the device databases with onboarding done and no progress or
/// answers left from earlier runs.
Future<AppStore> _freshStore() async {
  final services = await openAppServices();
  await services.settings.save(_settings);
  final words = await services.dictionary.words();
  await services.progress.remove([
    for (final word in words)
      for (final direction in Direction.values) CardKey(word.id, direction),
  ]);
  final store = AppStore(services);
  await store.load();

  return store;
}

Future<void> _swipe(WidgetTester tester, SwipeSide side) async {
  await tester.fling(find.byType(SwipeCard), Offset(side.sign * 300, 0), 2000);
  await tester.pumpAndSettle();
}
