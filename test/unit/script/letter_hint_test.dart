import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/domain/script/input_script.dart';
import 'package:rec_po_rec/domain/script/letter_hint.dart';

LetterHint? _serbian(
  String input,
  String expected, {
  bool strict = false,
  InputScript fallback = InputScript.latin,
}) => LetterHint.next(
  AnswerAttempt(
    input: input,
    expected: expected,
    target: AnswerTarget.serbian,
    strict: strict,
  ),
  fallback: fallback,
);

LetterHint? _translation(String input, String expected, {bool whole = false}) =>
    LetterHint.next(
      AnswerAttempt(
        input: input,
        expected: expected,
        target: AnswerTarget.translation,
        wholeTranslation: whole,
      ),
    );

void main() {
  group('Serbian answer in Latin', () {
    const cases = [
      ('', 'voda', 'v', 'v'),
      ('v', 'voda', 'vo', 'o'),
      ('vo', 'voda', 'vod', 'd'),
      ('VO', 'voda', 'vod', 'd'),
      ('  vo', 'voda', 'vod', 'd'),
      ('vox', 'voda', 'vod', 'd'),
      ('x', 'voda', 'v', 'v'),
      ('dobar', 'Dobar dan', 'Dobar ', ' '),
      ('dobar  d', 'Dobar dan', 'Dobar da', 'a'),
      ('l', 'ljab', 'lj', 'lj'),
      ('lja', 'ljab', 'ljab', 'b'),
      ('a', 'anjx', 'anj', 'nj'),
      ('in', 'injekcija', 'inj', 'j'),
      ('d', 'džab', 'dž', 'dž'),
      // Letters typed without diacritics match and come back spelled right.
      ('c', 'čab', 'ča', 'a'),
      ('cas', 'čašx', 'čašx', 'x'),
      ('dj', 'đab', 'đa', 'a'),
      ('d', 'đab', 'đa', 'a'),
      ('dz', 'džab', 'dža', 'a'),
      ('ć', 'čab', 'č', 'č'),
    ];
    for (final (input, expected, text, letter) in cases) {
      test('"$input" for $expected → $text', () {
        expect(
          _serbian(input, expected),
          LetterHint(text: text, letter: letter),
        );
      });
    }

    test('nothing to add to a whole answer', () {
      expect(_serbian('voda', 'voda'), isNull);
      expect(_serbian('VODA ', 'voda'), isNull);
      expect(_serbian('cašx', 'čašx'), isNull);
    });
  });

  group('strict check', () {
    test('letters without diacritics do not match', () {
      expect(
        _serbian('c', 'čab', strict: true),
        const LetterHint(text: 'č', letter: 'č'),
      );
      expect(
        _serbian('cašx', 'čašx', strict: true),
        const LetterHint(text: 'č', letter: 'č'),
      );
    });
  });

  group('Serbian answer in Cyrillic', () {
    const cases = [
      ('в', 'voda', 'во', 'о'),
      ('ВО', 'voda', 'вод', 'д'),
      ('и', 'injekcija', 'ин', 'н'),
      ('инј', 'injekcija', 'инје', 'е'),
      ('а', 'anjx', 'ањ', 'њ'),
      ('ан', 'anjx', 'ањ', 'њ'),
      ('ц', 'čab', 'ч', 'ч'),
      ('й', 'jab', 'ј', 'ј'),
      ('добар', 'Dobar dan', 'Добар ', ' '),
    ];
    for (final (input, expected, text, letter) in cases) {
      test('"$input" for $expected → $text', () {
        expect(
          _serbian(input, expected),
          LetterHint(text: text, letter: letter),
        );
      });
    }

    test('nothing to add to a whole answer', () {
      expect(_serbian('вода', 'voda'), isNull);
    });
  });

  group('punctuation', () {
    test('is left out of the hint', () {
      expect(_serbian('dobar dan', 'Dobar dan!'), isNull);
      expect(_serbian('добар дан', 'Dobar dan.'), isNull);
      expect(
        _serbian('dobar,', 'Dobar, dan.'),
        const LetterHint(text: 'Dobar ', letter: ' '),
      );
      expect(_serbian('', '«voda»'), const LetterHint(text: 'v', letter: 'v'));
      expect(_translation('добрый день', 'Добрый день!'), isNull);
      expect(
        _translation('добрый', 'Добрый день!'),
        const LetterHint(text: 'Добрый ', letter: ' '),
      );
    });
  });

  group('empty input', () {
    test('uses the fallback script', () {
      expect(
        _serbian('', 'ljab', fallback: InputScript.cyrillic),
        const LetterHint(text: 'љ', letter: 'љ'),
      );
      expect(_serbian(' ', 'ljab'), const LetterHint(text: 'lj', letter: 'lj'));
      expect(
        _serbian('', 'ljab', fallback: InputScript.unknown),
        const LetterHint(text: 'lj', letter: 'lj'),
      );
    });

    test('a typed letter wins over the fallback', () {
      expect(
        _serbian('v', 'voda', fallback: InputScript.cyrillic),
        const LetterHint(text: 'vo', letter: 'o'),
      );
    });
  });

  group('translation', () {
    const cases = [
      ('', 'буква, письмо', 'б', 'б'),
      ('пи', 'буква, письмо', 'пис', 'с'),
      ('Бу', 'буква, письмо', 'бук', 'к'),
      ('х', 'буква, письмо', 'б', 'б'),
      ('е', 'ёж', 'ёж', 'ж'),
      ('в', 'Вода', 'Во', 'о'),
    ];
    for (final (input, expected, text, letter) in cases) {
      test('"$input" for $expected → $text', () {
        expect(
          _translation(input, expected),
          LetterHint(text: text, letter: letter),
        );
      });
    }

    test('nothing to add to a whole meaning', () {
      expect(_translation('буква', 'буква, письмо'), isNull);
      expect(_translation('письмо', 'буква, письмо'), isNull);
    });

    test('nothing to hint without a translation', () {
      expect(_translation('', ' , '), isNull);
    });
  });

  group('whole translation', () {
    test('is one meaning, commas and all', () {
      expect(_translation('пожалуйста', 'Счёт, пожалуйста'), isNull);
      expect(
        _translation('пожалуйста', 'Счёт, пожалуйста', whole: true),
        const LetterHint(text: 'С', letter: 'С'),
      );
      expect(
        _translation('счет,', 'Счёт, пожалуйста', whole: true),
        const LetterHint(text: 'Счёт ', letter: ' '),
      );
      expect(
        _translation('счёт пожалуйста', 'Счёт, пожалуйста.', whole: true),
        isNull,
      );
    });
  });
}
