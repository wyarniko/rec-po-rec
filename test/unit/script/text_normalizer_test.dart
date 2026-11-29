import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/script/text_normalizer.dart';

void main() {
  test('squeeze trims and collapses whitespace', () {
    expect(TextNormalizer.squeeze('  Dobar \t  dan \n'), 'Dobar dan');
    expect(TextNormalizer.squeeze('   '), '');
  });

  group('withoutPunctuation', () {
    const cases = [
      ('Dobar dan!', 'Dobar dan'),
      ('  Dobar,dan. ', 'Dobar dan'),
      ('voda?! … «voda» "voda" „voda“ ‘voda’', 'voda voda voda voda voda'),
      ('a;b:c', 'a b c'),
      ('Счёт, пожалуйста.', 'Счёт пожалуйста'),
      ('!?', ''),
      ('voda-abc', 'voda-abc'),
    ];
    for (final (text, plain) in cases) {
      test('"$text"', () {
        expect(TextNormalizer.withoutPunctuation(text), plain);
      });
    }
  });

  test('comparable also lower-cases', () {
    expect(TextNormalizer.comparable('  DOBAR   Dan '), 'dobar dan');
    expect(TextNormalizer.comparable('ČĆĐŠŽ'), 'čćđšž');
  });

  group('serbianKey', () {
    const cases = [
      ('voda', 'voda'),
      ('Вода', 'voda'),
      (' Dobar   dan ', 'dobar dan'),
      ('ДОБАР ДАН', 'dobar dan'),
      ('ЉАБ', 'ljab'),
      ('čab', 'čab'),
      ('c\u030Cab', 'čab'),
    ];
    for (final (text, key) in cases) {
      test('$text → $key', () {
        expect(TextNormalizer.serbianKey(text), key);
      });
    }

    test('keeps diacritics', () {
      expect(TextNormalizer.serbianKey('čab'), isNot('cab'));
    });
  });

  test('russian reads ё as е', () {
    expect(TextNormalizer.russian('  Ёж  '), 'еж');
    expect(TextNormalizer.russian('ЕЖ'), 'еж');
  });

  group('meanings', () {
    const cases = [
      ('вода', ['вода']),
      ('буква, письмо', ['буква', 'письмо']),
      (' буква ,,  письмо  ,', ['буква', 'письмо']),
      ('', <String>[]),
    ];
    for (final (translation, meanings) in cases) {
      test('"$translation"', () {
        expect(TextNormalizer.meanings(translation), meanings);
      });
    }
  });

  group('composeDiacritics', () {
    const cases = [
      ('c\u030C', 'č'),
      ('c\u0301', 'ć'),
      ('s\u030C', 'š'),
      ('z\u030C', 'ž'),
      ('C\u030C S\u030C Z\u030C C\u0301', 'Č Š Ž Ć'),
      ('čćšž', 'čćšž'),
      ('a\u030C', 'a\u030C'),
    ];
    for (final (text, composed) in cases) {
      test(composed, () {
        expect(TextNormalizer.composeDiacritics(text), composed);
      });
    }
  });
}
