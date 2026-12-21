import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/core/time/clock.dart';
import 'package:rec_po_rec/data/memory/memory_app_services.dart';
import 'package:rec_po_rec/domain/learning/session_engine.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/learning/session_request.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';

class _FixedClock implements Clock {
  new(this.time);

  DateTime time;

  @override
  DateTime now() => time;
}

const _first = Category(
  id: 'first-words',
  title: 'Первые слова',
  sortOrder: 10,
);
const _false = Category(
  id: 'false-friends',
  title: 'Ложные друзья',
  sortOrder: 80,
);

const _voda = Word(
  id: 'voda',
  serbian: 'voda',
  translation: 'вода',
  frequencyRank: 1,
  categoryIds: ['first-words'],
);
const _ruka = Word(
  id: 'ruka',
  serbian: 'ruka',
  translation: 'рука',
  frequencyRank: 2,
  categoryIds: ['first-words'],
);
const _slovo = Word(
  id: 'slovo',
  serbian: 'slovo',
  translation: 'буква',
  frequencyRank: 3,
  categoryIds: ['false-friends'],
);

void main() {
  late _FixedClock clock;
  late AppStore store;

  setUp(() async {
    clock = _FixedClock(DateTime(2026, 11, 28, 10));
    store = AppStore(
      memoryAppServices(
        words: const [_voda, _ruka, _slovo],
        categories: const [_first, _false],
        settings: const AppSettings(selectedCategoryIds: {'first-words'}),
        clock: clock,
      ),
    );
    await store.load();
  });

  SessionEngine engine() => SessionEngine(
    SessionRequest(
      mode: SessionMode.newWords,
      settings: store.settings,
      newCandidates: store.newCandidates(),
      progress: store.progress,
    ),
  );

  test('new candidates come from the selected categories by frequency', () {
    expect(store.newCandidates(), [_voda, _ruka]);
  });

  test('a swipe is applied to memory and can be undone', () async {
    final session = engine();
    await store.applyAnswer(session.answer(knew: false, now: clock.now()));

    expect(store.stateOf('voda'), LearningState.learning);
    expect(store.newCandidates(), [_ruka]);

    await store.applyUndo(session.undo()!);

    expect(store.stateOf('voda'), LearningState.newWord);
    expect(store.log, isEmpty);
  });

  test(
    'memorized words count toward the daily goal and reach review',
    () async {
      final session = engine();
      await store.applyAnswer(session.answer(knew: false, now: clock.now()));
      await store.applyAnswer(session.answer(knew: false, now: clock.now()));
      while (session.current != null) {
        await store.applyAnswer(session.answer(knew: true, now: clock.now()));
      }

      expect(store.dailyProgress().memorized, 2);
      expect(store.dueCards(), isEmpty);

      clock.time = clock.time.add(const Duration(minutes: 31));
      expect(store.dueCards().map((card) => card.key.wordId), ['voda', 'ruka']);
      expect(store.streak().current, 1);
    },
  );

  test('enabling a second direction puts memorized words on review', () async {
    const key = CardKey('voda', Direction.production);
    await store.saveProgress([
      CardProgress(
        key: key,
        state: LearningState.reviewing,
        reviewNumber: 2,
        dueAt: clock.time,
      ),
    ]);

    await store.updateSettings(
      store.settings.copyWith(reviewDirection: DirectionMode.both),
    );

    final added = store.cardOf(const CardKey('voda', Direction.recognition));
    expect(added.state, LearningState.reviewing);
    expect(added.dueAt, clock.time.add(const Duration(days: 1)));
  });

  test('own words join the catalog and can be deleted', () async {
    await store.saveCustomWord(
      const Word(
        id: 'custom-1',
        serbian: 'abc',
        translation: 'проверка',
        frequencyRank: 1000,
        isCustom: true,
      ),
    );
    expect(store.catalog.wordById('custom-1')?.categoryIds, [
      Category.customWordsId,
    ]);

    await store.deleteWord('custom-1');
    expect(store.catalog.wordById('custom-1'), isNull);
  });

  test('a built-in word is hidden and restored', () async {
    await store.deleteWord('ruka');
    expect(store.catalog.wordById('ruka'), isNull);

    await store.restoreWord('ruka');
    expect(store.catalog.wordById('ruka'), isNotNull);
  });

  test('«начать учить» moves a familiar word to learning', () async {
    await store.saveProgress([
      const CardProgress(
        key: CardKey('slovo', Direction.production),
        state: LearningState.familiar,
      ),
    ]);

    await store.startLearningWord('slovo');

    expect(store.stateOf('slovo'), LearningState.learning);
  });

  group('Several words at once', () {
    const known = CardProgress(
      key: CardKey('slovo', Direction.production),
      state: LearningState.familiar,
    );

    test('start learning, words already studied are left alone', () async {
      await store.saveProgress([known]);
      await store.startLearningWords(['ruka']);

      final undo = await store.startLearningWords(['slovo', 'ruka']);

      expect(store.stateOf('slovo'), LearningState.learning);
      expect(undo.restore, [known]);
      expect(undo.remove, isEmpty);

      await store.applyUndo(undo);
      expect(store.stateOf('slovo'), LearningState.familiar);
      expect(store.stateOf('ruka'), LearningState.learning);
    });

    test('become familiar only when new, and new again on undo', () async {
      await store.startLearningWords(['slovo']);

      final undo = await store.markWordsKnown(['ruka', 'slovo']);

      expect(store.stateOf('ruka'), LearningState.familiar);
      expect(store.stateOf('slovo'), LearningState.learning);

      await store.applyUndo(undo);
      expect(store.stateOf('ruka'), LearningState.newWord);
      final stored = await store.services.progress.allProgress();
      expect(stored.keys.map((key) => key.wordId), ['slovo']);
    });

    test('are hidden and restored, own words stay', () async {
      await store.saveCustomWord(
        const Word(
          id: 'custom-1',
          serbian: 'voz',
          translation: 'поезд',
          frequencyRank: 1,
          isCustom: true,
        ),
      );

      await store.hideWords(['ruka', 'slovo', 'custom-1']);
      expect(store.catalog.wordById('ruka'), isNull);
      expect(store.catalog.wordById('slovo'), isNull);
      expect(store.catalog.wordById('custom-1'), isNotNull);

      await store.restoreWords(['ruka', 'slovo']);
      expect(store.catalog.wordById('ruka'), isNotNull);
      expect(store.catalog.wordById('slovo'), isNotNull);
    });
  });
}
