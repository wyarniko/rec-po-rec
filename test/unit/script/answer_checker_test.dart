import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/domain/script/answer_check.dart';
import 'package:rec_po_rec/domain/script/answer_checker.dart';

AnswerVerdict _serbian(String input, String expected, {bool strict = false}) =>
    AnswerChecker.check(
      AnswerAttempt(
        input: input,
        expected: expected,
        target: AnswerTarget.serbian,
        strict: strict,
      ),
    ).verdict;

AnswerVerdict _translation(
  String input,
  String expected, {
  bool whole = false,
}) => AnswerChecker.check(
  AnswerAttempt(
    input: input,
    expected: expected,
    target: AnswerTarget.translation,
    wholeTranslation: whole,
  ),
).verdict;

void main() {
  const correct = AnswerVerdict.correct;
  const plain = AnswerVerdict.correctWithoutDiacritics;
  const wrong = AnswerVerdict.wrong;

  group('Serbian answer', () {
    const cases = [
      // Case and spaces.
      ('voda', 'voda', correct),
      ('Voda', 'voda', correct),
      ('VODA', 'voda', correct),
      ('  voda  ', 'voda', correct),
      ('dobar   dan', 'Dobar dan', correct),
      ('vode', 'voda', wrong),
      ('vod', 'voda', wrong),
      ('', 'voda', wrong),
      ('   ', 'voda', wrong),
      // Cyrillic.
      ('вода', 'voda', correct),
      ('ВОДА', 'voda', correct),
      (' Добар  дан ', 'Dobar dan', correct),
      ('инјекција', 'injekcija', correct),
      ('ињекција', 'injekcija', wrong),
      ('љ', 'lj', correct),
      ('ль', 'lj', wrong),
      ('њ', 'nj', correct),
      ('нь', 'nj', wrong),
      ('нј', 'nj', wrong),
      ('ј', 'j', correct),
      ('й', 'j', wrong),
      ('џ', 'dž', correct),
      ('дж', 'dž', wrong),
      ('ч', 'č', correct),
      ('ц', 'č', wrong),
      ('цабц', 'čabc', wrong),
      ('ђ', 'đ', correct),
      ('д', 'đ', wrong),
      // Latin without diacritics.
      ('čabc', 'čabc', correct),
      ('cabc', 'čabc', plain),
      ('Cabc', 'čabc', plain),
      ('ćabc', 'čabc', wrong),
      ('cx', 'ćx', plain),
      ('čx', 'ćx', wrong),
      ('sab', 'šab', plain),
      ('zabx', 'žabx', plain),
      ('đab', 'đab', correct),
      ('djab', 'đab', plain),
      ('Djab', 'đab', plain),
      ('dab', 'đab', plain),
      ('ab', 'đab', wrong),
      ('džab', 'džab', correct),
      ('dzab', 'džab', plain),
      ('dab', 'džab', wrong),
      ('djab', 'džab', wrong),
      ('časd', 'čašđ', plain),
      ('casdj', 'čašđ', plain),
      ('cabc', 'cabc', correct),
      ('čabc', 'cabc', wrong),
      ('lj', 'lj', correct),
      ('l', 'lj', wrong),
      // Punctuation does not count, a mark reads as a space.
      ('dobar dan', 'Dobar dan!', correct),
      ('Dobar dan.', 'Dobar dan', correct),
      ('dobar, dan', 'Dobar dan', correct),
      ('dobar,dan', 'Dobar, dan.', correct),
      ('«voda»', 'voda', correct),
      ('"voda"…', 'voda', correct),
      ('voda?', 'voda', correct),
      ('Добар дан!', 'Dobar dan.', correct),
      ('cabc!', 'čabc', plain),
      ('dobardan', 'Dobar dan!', wrong),
      ('!', 'voda', wrong),
    ];
    for (final (input, expected, verdict) in cases) {
      test('"$input" for $expected → ${verdict.name}', () {
        expect(_serbian(input, expected), verdict);
      });
    }
  });

  group('strict check', () {
    const cases = [
      ('čabc', 'čabc', correct),
      ('ČABC', 'čabc', correct),
      ('cabc', 'čabc', wrong),
      ('djab', 'đab', wrong),
      ('dzab', 'džab', wrong),
      ('вода', 'voda', correct),
    ];
    for (final (input, expected, verdict) in cases) {
      test('"$input" for $expected → ${verdict.name}', () {
        expect(_serbian(input, expected, strict: true), verdict);
      });
    }
  });

  group('translation answer', () {
    const cases = [
      ('вода', 'вода', correct),
      ('Вода', 'вода', correct),
      ('  вода ', 'вода', correct),
      ('вод', 'вода', wrong),
      ('', 'вода', wrong),
      ('voda', 'вода', wrong),
      ('буква', 'буква, письмо', correct),
      ('письмо', 'буква, письмо', correct),
      ('буква, письмо', 'буква, письмо', correct),
      ('письмо ,буква', 'буква, письмо', correct),
      ('буква, стул', 'буква, письмо', wrong),
      ('буква письмо', 'буква, письмо', wrong),
      ('еж', 'ёж', correct),
      ('ёж', 'еж', correct),
      ('добрый  день', 'Добрый день', correct),
      // Punctuation does not count; commas still part meanings.
      ('добрый день', 'Добрый день!', correct),
      ('Добрый день!', 'добрый день', correct),
      ('вода.', 'вода', correct),
      ('«буква»', 'буква, письмо', correct),
      ('!', 'вода', wrong),
      ('пожалуйста', 'Счёт, пожалуйста', correct),
    ];
    for (final (input, expected, verdict) in cases) {
      test('"$input" for $expected → ${verdict.name}', () {
        expect(_translation(input, expected), verdict);
      });
    }

    group('whole translation', () {
      const cases = [
        ('Счёт, пожалуйста', 'Счёт, пожалуйста', correct),
        ('счет пожалуйста', 'Счёт, пожалуйста.', correct),
        ('  Счёт,пожалуйста! ', 'Счёт, пожалуйста', correct),
        ('пожалуйста', 'Счёт, пожалуйста', wrong),
        ('счёт', 'Счёт, пожалуйста', wrong),
        ('пожалуйста, счёт', 'Счёт, пожалуйста', wrong),
        ('', 'Счёт, пожалуйста', wrong),
        ('вода', 'вода', correct),
      ];
      for (final (input, expected, verdict) in cases) {
        test('"$input" for $expected → ${verdict.name}', () {
          expect(_translation(input, expected, whole: true), verdict);
        });
      }
    });

    test('meanings', () {
      expect(AnswerChecker.meanings(' Буква, «письмо»! ', whole: false), [
        'буква',
        'письмо',
      ]);
      expect(AnswerChecker.meanings('Счёт, пожалуйста.', whole: true), [
        'счет пожалуйста',
      ]);
      expect(AnswerChecker.meanings(' , !', whole: false), isEmpty);
    });

    test('ignores the strict check', () {
      final check = AnswerChecker.check(
        const AnswerAttempt(
          input: 'еж',
          expected: 'ёж',
          target: AnswerTarget.translation,
          strict: true,
        ),
      );
      expect(check.verdict, correct);
    });
  });

  group('result', () {
    test('carries the correct spelling', () {
      final check = AnswerChecker.check(
        const AnswerAttempt(
          input: 'cabc',
          expected: '  čabc ',
          target: AnswerTarget.serbian,
        ),
      );
      expect(check, const AnswerCheck(verdict: plain, correctSpelling: 'čabc'));
      expect(check.isAccepted, isTrue);
    });

    test('carries the whole translation', () {
      final check = AnswerChecker.check(
        const AnswerAttempt(
          input: 'стул',
          expected: 'буква,  письмо',
          target: AnswerTarget.translation,
        ),
      );
      expect(
        check,
        const AnswerCheck(verdict: wrong, correctSpelling: 'буква, письмо'),
      );
      expect(check.isAccepted, isFalse);
    });
  });

  test('spellings without diacritics', () {
    expect(AnswerChecker.spellingsWithoutDiacritics('č'), ['c']);
    expect(AnswerChecker.spellingsWithoutDiacritics('ć'), ['c']);
    expect(AnswerChecker.spellingsWithoutDiacritics('š'), ['s']);
    expect(AnswerChecker.spellingsWithoutDiacritics('ž'), ['z']);
    expect(AnswerChecker.spellingsWithoutDiacritics('đ'), ['dj', 'd']);
    expect(AnswerChecker.spellingsWithoutDiacritics('dž'), ['dz']);
    expect(AnswerChecker.spellingsWithoutDiacritics('a'), isEmpty);
  });
}
