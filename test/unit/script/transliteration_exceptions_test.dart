import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/script/transliteration_exceptions.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

void main() {
  group('built-in entries', () {
    for (final MapEntry(key: latin, value: cyrillic)
        in TransliterationExceptions.builtIn.entries.entries) {
      test('$latin is lower-case and transliterates to $cyrillic', () {
        expect(latin, latin.toLowerCase());
        expect(Transliterator.toCyrillic(latin), cyrillic);
        expect(Transliterator.toLatin(cyrillic), latin);
      });

      test('$latin differs from the letter-by-letter spelling', () {
        expect(
          Transliterator.toCyrillic(
            latin,
            exceptions: TransliterationExceptions.none,
          ),
          isNot(cyrillic),
        );
      });
    }
  });

  group('stemAt', () {
    const exceptions = TransliterationExceptions({
      'abnj': 'абнј',
      'abnjab': 'абнјаб',
    });

    test('finds a stem at the index, ignoring case', () {
      expect(exceptions.stemAt('abnjo', 0)?.key, 'abnj');
      expect(exceptions.stemAt('x ABNJ', 2)?.key, 'abnj');
    });

    test('prefers the longest stem', () {
      expect(exceptions.stemAt('abnjabc', 0)?.key, 'abnjab');
    });

    test('finds nothing when the text is shorter or different', () {
      expect(exceptions.stemAt('abn', 0), isNull);
      expect(exceptions.stemAt('abnj', 1), isNull);
      expect(TransliterationExceptions.none.stemAt('abnj', 0), isNull);
    });
  });
}
