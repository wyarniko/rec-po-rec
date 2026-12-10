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

/// Form cards of `voda` (ADR 0004) through learning, on the real databases
/// and the shipped dictionary: the word is held for five days, so its forms
/// are open, and two new forms a day come to learning. Progress and answers
/// of earlier runs are wiped.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('new form cards go through learning', (tester) async {
    final store = await _storeWithOpenForms();
    expect(store.formDeck().toLearn, hasLength(2));
    await tester.pumpWidget(
      RecPoRecApp(store: store, speech: SilentSpeechService()),
    );
    await tester.pumpAndSettle();

    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(
          MaterialPageRoute<void>(
            builder: (context) =>
                const SessionScreen(mode: SessionMode.newWords),
          ),
        );
    await tester.pumpAndSettle();

    for (var card = 0; card < 2; card++) {
      expect(find.text('ВСТАВЬТЕ ФОРМУ'), findsOneWidget);
      await tester.tap(find.text('Показать ответ'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining(' от voda', findRichText: true),
        findsOneWidget,
      );
      await tester.fling(find.byType(SwipeCard), const Offset(-300, 0), 2000);
      await tester.pumpAndSettle();
    }

    expect(store.formProgress, hasLength(2));
    for (final card in store.formProgress.values) {
      expect(card.state, LearningState.reviewing, reason: '${card.key}');
    }
    expect(store.stateOf('voda'), LearningState.reviewing);
    expect(store.dailyProgress().memorized, 0);
  });
}

const _settings = AppSettings(
  selectedCategoryIds: {'first-words'},
  onboardingCompleted: true,
  gestureHintShown: true,
  formDrills: true,
  newFormsPerDay: 2,
);

/// A store on the device databases where `voda` is held for five days in
/// the default direction and nothing else has progress.
Future<AppStore> _storeWithOpenForms() async {
  final services = await openAppServices();
  await services.settings.save(_settings);
  final sentences = await services.dictionary.formSentences();
  final words = await services.dictionary.words();
  await services.progress.resetAll();
  await services.progress.remove([
    for (final word in words)
      for (final direction in Direction.values) CardKey(word.id, direction),
    for (final MapEntry(:key, :value) in sentences.entries)
      for (final sentence in value) CardKey.form(key, sentence.form),
  ]);
  final now = DateTime.now();
  await services.progress.save([
    CardProgress(
      key: const CardKey('voda', Direction.production),
      state: LearningState.reviewing,
      reviewNumber: 4,
      interval: const Duration(days: 5),
      dueAt: now.add(const Duration(days: 5)),
      lastAnsweredAt: now,
    ),
  ]);
  final store = AppStore(services);
  await store.load();

  return store;
}
