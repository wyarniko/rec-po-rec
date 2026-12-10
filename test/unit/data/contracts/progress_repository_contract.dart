import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/repository/progress_repository.dart';

const _vodaProduction = CardKey('voda', Direction.production);
const _vodaRecognition = CardKey('voda', Direction.recognition);
const _rukaProduction = CardKey('ruka', Direction.production);
const _sam = CardKey.form('biti', 'sam');
const _si = CardKey.form('biti', 'si');
const _bitiProduction = CardKey('biti', Direction.production);

/// Microseconds on purpose: undo removes log entries by exact time.
final _morning = DateTime(2026, 3, 1, 9, 30, 15, 250, 125);

DateTime _at(Duration offset) => _morning.add(offset);

CardProgress _reviewing(CardKey key, {int reviewNumber = 2}) => CardProgress(
  key: key,
  state: LearningState.reviewing,
  reviewNumber: reviewNumber,
  ease: 2.75,
  interval: const Duration(hours: 3, microseconds: 7),
  dueAt: _at(const Duration(hours: 3)),
  lastAnsweredAt: _morning,
);

AnswerLogEntry _entry(CardKey card, Duration offset, {bool knew = true}) =>
    AnswerLogEntry(
      at: _at(offset),
      card: card,
      phase: LearningPhase.learning,
      knew: knew,
      intervalBefore: const Duration(minutes: 30),
      intervalAfter: const Duration(hours: 3),
      stateBefore: LearningState.learning,
      stateAfter: LearningState.reviewing,
    );

List<Object?> _fields(AnswerLogEntry entry) => [
  entry.at,
  entry.card,
  entry.phase,
  entry.knew,
  entry.intervalBefore,
  entry.intervalAfter,
  entry.stateBefore,
  entry.stateAfter,
];

Future<List<List<Object?>>> _log(ProgressRepository repository) async =>
    (await repository.logSince(DateTime(2000))).map(_fields).toList();

/// Behaviour every [ProgressRepository] shares; [create] builds an empty
/// one.
void progressRepositoryContract(Future<ProgressRepository> Function() create) {
  group('ProgressRepository contract', () {
    late ProgressRepository repository;

    setUp(() async => repository = await create());

    test('starts empty', () async {
      expect(await repository.allProgress(), isEmpty);
      expect(await repository.logSince(DateTime(2000)), isEmpty);
    });

    test('reads back saved cards with every field', () async {
      final cards = [
        _reviewing(_vodaProduction),
        const CardProgress(key: _rukaProduction, state: LearningState.familiar),
      ];

      await repository.save(cards);

      expect(await repository.allProgress(), {
        _vodaProduction: cards.first,
        _rukaProduction: cards.last,
      });
    });

    test('replaces a saved card', () async {
      await repository.save([_reviewing(_vodaProduction)]);
      final mastered = _reviewing(
        _vodaProduction,
        reviewNumber: 7,
      ).copyWith(state: LearningState.mastered, clearSchedule: true);

      await repository.save([mastered]);

      expect(await repository.allProgress(), {_vodaProduction: mastered});
    });

    test('forgets a card saved in the new state', () async {
      await repository.save([
        _reviewing(_vodaProduction),
        _reviewing(_rukaProduction),
      ]);

      await repository.save([const CardProgress.fresh(_vodaProduction)]);

      expect((await repository.allProgress()).keys, [_rukaProduction]);
    });

    test('appends the log with every field', () async {
      final entry = _entry(_vodaProduction, Duration.zero, knew: false);

      await repository.save([_reviewing(_vodaProduction)], log: [entry]);

      expect(await _log(repository), [_fields(entry)]);
    });

    test('keeps optional log fields empty', () async {
      final entry = AnswerLogEntry(
        at: _morning,
        card: _vodaRecognition,
        phase: LearningPhase.selection,
        knew: true,
      );

      await repository.save(const [], log: [entry]);

      expect(await _log(repository), [_fields(entry)]);
    });

    test('returns the log from a moment on, oldest first', () async {
      final latest = _entry(_vodaProduction, const Duration(hours: 2));
      final early = _entry(_rukaProduction, const Duration(hours: 1));
      final tie = _entry(_vodaRecognition, const Duration(hours: 1));
      await repository.save(
        const [],
        log: [_entry(_vodaProduction, Duration.zero)],
      );
      await repository.save(const [], log: [latest, early, tie]);

      final log = await repository.logSince(_at(const Duration(hours: 1)));

      expect(log.map(_fields), [_fields(early), _fields(tie), _fields(latest)]);
    });

    test('remove deletes the cards and their log since a moment', () async {
      final before = _entry(_vodaProduction, Duration.zero);
      final undone = _entry(_vodaProduction, const Duration(minutes: 5));
      final other = _entry(_rukaProduction, const Duration(minutes: 5));
      await repository.save(
        [_reviewing(_vodaProduction), _reviewing(_rukaProduction)],
        log: [before, undone, other],
      );

      await repository.remove([_vodaProduction], logSince: undone.at);

      expect((await repository.allProgress()).keys, [_rukaProduction]);
      expect(await _log(repository), [_fields(before), _fields(other)]);
    });

    test(
      'remove without a moment deletes the whole log of the cards',
      () async {
        final other = _entry(_vodaRecognition, Duration.zero);
        await repository.save(
          [_reviewing(_vodaProduction), _reviewing(_vodaRecognition)],
          log: [_entry(_vodaProduction, Duration.zero), other],
        );

        await repository.remove([_vodaProduction]);

        expect((await repository.allProgress()).keys, [_vodaRecognition]);
        expect(await _log(repository), [_fields(other)]);
      },
    );

    test('undo restores the previous card after remove', () async {
      final previous = _reviewing(_vodaProduction);
      final answer = _entry(_vodaProduction, const Duration(hours: 4));
      await repository.save([previous]);
      await repository.save(
        [previous.copyWith(reviewNumber: 3)],
        log: [answer],
      );

      await repository.remove([_vodaProduction], logSince: answer.at);
      await repository.save([previous]);

      expect(await repository.allProgress(), {_vodaProduction: previous});
      expect(await _log(repository), isEmpty);
    });

    test('resetWords forgets both directions and keeps the log', () async {
      final entry = _entry(_vodaProduction, Duration.zero);
      await repository.save(
        [
          _reviewing(_vodaProduction),
          _reviewing(_vodaRecognition),
          _reviewing(_rukaProduction),
        ],
        log: [entry],
      );

      await repository.resetWords(['voda', 'missing']);

      expect((await repository.allProgress()).keys, [_rukaProduction]);
      expect(await _log(repository), [_fields(entry)]);
    });

    group('form cards', () {
      test('are read back apart from the word cards', () async {
        final cards = [
          _reviewing(_bitiProduction),
          _reviewing(_sam),
          const CardProgress(key: _si, state: LearningState.learning),
        ];

        await repository.save(cards);

        expect(await repository.allProgress(), {
          _bitiProduction: cards[0],
          _sam: cards[1],
          _si: cards[2],
        });
      });

      test('keep their form in the log', () async {
        final form = _entry(_sam, Duration.zero);
        final word = _entry(_bitiProduction, const Duration(minutes: 1));

        await repository.save(const [], log: [form, word]);

        expect(await _log(repository), [_fields(form), _fields(word)]);
      });

      test('remove takes back one form and leaves the word card', () async {
        final word = _entry(_bitiProduction, Duration.zero);
        final other = _entry(_si, const Duration(minutes: 5));
        final undone = _entry(_sam, const Duration(minutes: 5));
        await repository.save(
          [_reviewing(_bitiProduction), _reviewing(_sam), _reviewing(_si)],
          log: [word, other, undone],
        );

        await repository.remove([_sam], logSince: undone.at);

        expect((await repository.allProgress()).keys, {_bitiProduction, _si});
        expect(await _log(repository), [_fields(word), _fields(other)]);
      });

      test('removing a word card keeps the log of its forms', () async {
        final form = _entry(_sam, const Duration(minutes: 5));
        await repository.save(
          [_reviewing(_bitiProduction), _reviewing(_sam)],
          log: [_entry(_bitiProduction, const Duration(minutes: 5)), form],
        );

        await repository.remove([_bitiProduction], logSince: form.at);

        expect((await repository.allProgress()).keys, [_sam]);
        expect(await _log(repository), [_fields(form)]);
      });

      test('resetWords keeps the progress of the forms', () async {
        await repository.save([_reviewing(_bitiProduction), _reviewing(_sam)]);

        await repository.resetWords(['biti']);

        expect((await repository.allProgress()).keys, [_sam]);
      });

      test('resetAll forgets every card and keeps the log', () async {
        final entry = _entry(_sam, Duration.zero);
        await repository.save(
          [_reviewing(_bitiProduction), _reviewing(_sam)],
          log: [entry],
        );

        await repository.resetAll();

        expect(await repository.allProgress(), isEmpty);
        expect(await _log(repository), [_fields(entry)]);
      });
    });
  });
}
