import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/script/transliteration_exceptions.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

void main() {
  group('toCyrillic', () {
    const cases = [
      ('voda', 'вода'),
      ('ruka', 'рука'),
      ('stolica', 'столица'),
      ('napisati', 'написати'),
      ('Dobar dan', 'Добар дан'),
      ('abcčćddžđefghijklljmnnjoprsštuvzž', 'абцчћдџђефгхијклљмнњопрсштувзж'),
      ('ABCČĆDDŽĐEFGHIJKLLJMNNJOPRSŠTUVZŽ', 'АБЦЧЋДЏЂЕФГХИЈКЛЉМНЊОПРСШТУВЗЖ'),
      ('lj nj dž', 'љ њ џ'),
      ('Lj Nj Dž', 'Љ Њ Џ'),
      ('LJ NJ DŽ', 'Љ Њ Џ'),
      ('Ljabc', 'Љабц'),
      ('LJABC', 'ЉАБЦ'),
      ('č ć đ š ž', 'ч ћ ђ ш ж'),
      ('Č Ć Đ Š Ž', 'Ч Ћ Ђ Ш Ж'),
      ('Dobar dan!', 'Добар дан!'),
      ('voda, ruka. (slovo) - 3', 'вода, рука. (слово) - 3'),
      ('  voda\t', '  вода\t'),
      ('q w x y', 'q w x y'),
      ('вода', 'вода'),
      ('', ''),
    ];
    for (final (latin, cyrillic) in cases) {
      test('$latin → $cyrillic', () {
        expect(Transliterator.toCyrillic(latin), cyrillic);
      });
    }
  });

  group('toCyrillic with the built-in exceptions', () {
    const cases = [
      ('injekcija', 'инјекција'),
      ('Injekcija', 'Инјекција'),
      ('INJEKCIJA', 'ИНЈЕКЦИЈА'),
      ('abc injekcija, abc', 'абц инјекција, абц'),
      ('(injekcija)', '(инјекција)'),
    ];
    for (final (latin, cyrillic) in cases) {
      test('$latin → $cyrillic', () {
        expect(Transliterator.toCyrillic(latin), cyrillic);
      });
    }

    test('without exceptions the pair is one letter', () {
      expect(
        Transliterator.toCyrillic(
          'injekcija',
          exceptions: TransliterationExceptions.none,
        ),
        'ињекција',
      );
    });

    test('a stem matches only at the start of a word', () {
      expect(Transliterator.toCyrillic('ainjekcija'), 'аињекција');
    });
  });

  group('toCyrillic with any exception list', () {
    const exceptions = TransliterationExceptions({
      'abnj': 'абнј',
      'odž': 'одж',
      'anj': 'анј',
      'anjnj': 'ањнј',
    });
    const cases = [
      ('abnj', 'абнј'),
      ('abnja', 'абнја'),
      ('abnjo abnje', 'абнјо абнје'),
      ('Abnjo', 'Абнјо'),
      ('ABNJE', 'АБНЈЕ'),
      ('xabnj', 'xабњ'),
      ('ab nj', 'аб њ'),
      ('odžab', 'оджаб'),
      ('Odža', 'Оджа'),
      ('anja', 'анја'),
      ('anjnja', 'ањнја'),
    ];
    for (final (latin, cyrillic) in cases) {
      test('$latin → $cyrillic', () {
        expect(
          Transliterator.toCyrillic(latin, exceptions: exceptions),
          cyrillic,
        );
      });
    }
  });

  group('toLatin', () {
    const cases = [
      ('вода', 'voda'),
      ('Добар дан', 'Dobar dan'),
      ('инјекција', 'injekcija'),
      ('абцчћдџђефгхијклљмнњопрсштувзж', 'abcčćddžđefghijklljmnnjoprsštuvzž'),
      ('љ њ џ', 'lj nj dž'),
      ('Љ Њ Џ', 'Lj Nj Dž'),
      ('Љабц', 'Ljabc'),
      ('ЉАБЦ', 'LJABC'),
      ('АЏ', 'ADŽ'),
      ('АЏ!', 'ADŽ!'),
      ('Џа', 'Dža'),
      ('Аџ', 'Adž'),
      ('ч ћ ђ ш ж ј', 'č ć đ š ž j'),
      ('Ч Ћ Ђ Ш Ж Ј', 'Č Ć Đ Š Ž J'),
      ('вода, рука!', 'voda, ruka!'),
      ('й ь ы э', 'й ь ы э'),
      ('voda', 'voda'),
      ('', ''),
    ];
    for (final (cyrillic, latin) in cases) {
      test('$cyrillic → $latin', () {
        expect(Transliterator.toLatin(cyrillic), latin);
      });
    }

    const roundTrips = [
      'voda',
      'Dobar dan',
      'injekcija',
      'Ljabc',
      'LJABC',
      'NJAB dž',
      'abcčćddžđefghijklljmnnjoprsštuvzž',
    ];
    for (final latin in roundTrips) {
      test('reverses toCyrillic for $latin', () {
        expect(Transliterator.toLatin(Transliterator.toCyrillic(latin)), latin);
      });
    }
  });

  group('cyrillicIndex', () {
    const cases = [
      ('voda', 1, 1),
      ('ljabc', 2, 1),
      ('anjo', 3, 2),
      ('džab', 2, 1),
      ('Dobar dan', 7, 7),
      ('injekcija', 3, 3),
      ('lja', 1, 1),
      ('voda', 0, 0),
      ('ljabc', 5, 4),
    ];
    for (final (latin, latinIndex, cyrillicIndex) in cases) {
      test('$latin[$latinIndex] → $cyrillicIndex', () {
        expect(Transliterator.cyrillicIndex(latin, latinIndex), cyrillicIndex);
      });
    }

    test('ignores an exception when asked to', () {
      expect(
        Transliterator.cyrillicIndex(
          'injekcija',
          3,
          exceptions: TransliterationExceptions.none,
        ),
        2,
      );
    });

    test('points at the same vowel in both scripts', () {
      for (final latin in ['ljanjedža', 'injekcija', 'Dobar dan']) {
        final cyrillic = Transliterator.toCyrillic(latin);
        for (var i = 0; i < latin.length; i++) {
          if (!'aeiouAEIOU'.contains(latin[i])) continue;
          expect(
            cyrillic[Transliterator.cyrillicIndex(latin, i)],
            Transliterator.toCyrillic(latin[i]),
            reason: '$latin[$i]',
          );
        }
      }
    });
  });

  group('letters', () {
    const cases = [
      ('ljanjedž', ['lj', 'a', 'nj', 'e', 'dž']),
      ('LJA Nje', ['LJ', 'A', ' ', 'Nj', 'e']),
      ('Dobar dan', ['D', 'o', 'b', 'a', 'r', ' ', 'd', 'a', 'n']),
      ('injekcija', ['i', 'n', 'j', 'e', 'k', 'c', 'i', 'j', 'a']),
      ('', <String>[]),
    ];
    for (final (latin, letters) in cases) {
      test(latin, () {
        expect(Transliterator.letters(latin), letters);
      });
    }

    test('each letter is one Cyrillic character', () {
      const latin = 'abcčćddžđefghijklljmnnjoprsštuvzž injekcija';
      expect(
        Transliterator.letters(latin).length,
        Transliterator.toCyrillic(latin).length,
      );
    });
  });

  group('isCyrillic', () {
    const cases = [
      ('вода', true),
      ('vodа', true),
      ('voda', false),
      ('č ć đ š ž', false),
      ('123 !', false),
      ('', false),
    ];
    for (final (text, cyrillic) in cases) {
      test('"$text" → $cyrillic', () {
        expect(Transliterator.isCyrillic(text), cyrillic);
      });
    }
  });
}
