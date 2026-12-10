import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/app_services.dart';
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

import '../learning/learning_fixtures.dart';

class _FixedClock implements Clock {
  new(this.time);

  DateTime time;

  @override
  DateTime now() => time;
}

const _verbs = Category(id: 'basic-verbs', title: 'Глаголы', sortOrder: 10);

const _on = AppSettings(
  selectedCategoryIds: {'basic-verbs'},
  formDrills: true,
  newFormsPerDay: 2,
);

void main() {
  late _FixedClock clock;
  late AppServices services;
  late AppStore store;

  Future<void> open(AppSettings settings, {Duration held = _fiveDays}) async {
    services = memoryAppServices(
      words: const [biti],
      categories: const [_verbs],
      formSentences: {
        'biti': [for (final card in bitiForms()) ...card.sentences],
      },
      settings: settings,
      clock: clock,
    );
    await services.progress.save([
      heldCard('biti', Direction.production, interval: held),
    ]);
    store = AppStore(services);
    await store.load();
  }

  /// A session of new words over the store, as the session screen builds it.
  SessionEngine engine() => SessionEngine(
    SessionRequest(
      mode: SessionMode.mixed,
      settings: store.settings,
      words: {for (final word in store.catalog.words) word.id: word},
      progress: store.progress,
      forms: store.formDeck(),
    ),
  );

  setUp(() => clock = _FixedClock(t0));

  test('form drills are off by default', () async {
    await open(const AppSettings(selectedCategoryIds: {'basic-verbs'}));

    expect(store.formDeck().isEmpty, isTrue);
    expect(store.formCounts(), (reviewing: 0, dueToday: 0));
  });

  test('a word held five days opens its forms up to the daily limit', () async {
    await open(_on);

    expect(
      [for (final card in store.formDeck().toLearn) card.form],
      ['sam', 'smo'],
    );
  });

  test('a word held less than five days opens no forms', () async {
    await open(_on, held: const Duration(days: 1));

    expect(store.formDeck().isEmpty, isTrue);
  });

  test('a hidden word or one outside the categories gives no forms', () async {
    await open(_on.copyWith(selectedCategoryIds: {'other'}));
    expect(store.formDeck().isEmpty, isTrue);

    await store.updateSettings(_on);
    await store.deleteWord('biti');
    expect(store.formDeck().isEmpty, isTrue);
  });

  test('an answered form card stays out of the word and the goal', () async {
    await open(_on);
    final session = engine();

    await store.applyAnswer(session.answer(knew: true, now: t0));

    const sam = CardKey.form('biti', 'sam');
    expect(store.formProgress[sam]?.state, LearningState.reviewing);
    expect(store.progress.containsKey(sam), isFalse);
    expect(store.stateOf('biti'), LearningState.reviewing);
    expect(store.dailyProgress().memorized, 0);
    expect(store.streak().current, 1);
    expect((await services.progress.allProgress())[sam], isNotNull);
  });

  test('started forms use up the daily limit', () async {
    await open(_on);
    final session = engine();
    await store.applyAnswer(session.answer(knew: false, now: t0));
    await store.applyAnswer(session.answer(knew: true, now: t0));

    expect([for (final card in store.formDeck().toLearn) card.form], ['sam']);

    clock.time = t0.add(const Duration(days: 1));
    expect(
      [for (final card in store.formDeck().toLearn) card.form],
      ['sam', 'si', 'je'],
    );
  });

  test('undo of a form answer takes it back', () async {
    await open(_on);
    final session = engine();
    await store.applyAnswer(session.answer(knew: true, now: t0));

    await store.applyUndo(session.undo()!);

    expect(store.formProgress, isEmpty);
    expect(store.log, isEmpty);
  });

  test('counts forms on review and due by the end of the day', () async {
    await open(_on);
    final session = engine();
    await store.applyAnswer(session.answer(knew: true, now: t0));

    expect(store.formCounts(), (reviewing: 1, dueToday: 1));
  });

  test('resetting a word keeps the progress of its forms', () async {
    await open(_on);
    await store.applyAnswer(engine().answer(knew: true, now: t0));

    await store.resetWords(['biti']);

    expect(store.formProgress, hasLength(1));
    expect(store.formDeck().isEmpty, isTrue);
    expect(store.formCounts(), (reviewing: 0, dueToday: 0));
  });

  test('resetting all progress forgets the forms too', () async {
    await open(_on);
    await store.applyAnswer(engine().answer(knew: true, now: t0));

    await store.resetAllProgress();

    expect(store.formProgress, isEmpty);
    expect(store.progress, isEmpty);
    expect(await services.progress.allProgress(), isEmpty);
  });

  test('turning the drills off keeps the progress', () async {
    await open(_on);
    await store.applyAnswer(engine().answer(knew: true, now: t0));

    await store.updateSettings(_on.copyWith(formDrills: false));

    expect(store.formDeck().isEmpty, isTrue);
    expect(store.formProgress, hasLength(1));
  });
}

const _fiveDays = Duration(days: 5);
