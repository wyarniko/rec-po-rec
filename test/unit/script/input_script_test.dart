import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/script/input_script.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

void main() {
  group('detectInputScript', () {
    const cases = [
      ('', InputScript.unknown),
      ('   ', InputScript.unknown),
      ('12 - !', InputScript.unknown),
      ('voda', InputScript.latin),
      ('Voda', InputScript.latin),
      ('š', InputScript.latin),
      ('Đ', InputScript.latin),
      ('вода', InputScript.cyrillic),
      ('ђ', InputScript.cyrillic),
      ('Љ', InputScript.cyrillic),
      ('й', InputScript.cyrillic),
      (' 1 voda', InputScript.latin),
      ('- вода', InputScript.cyrillic),
      ('vода', InputScript.latin),
      ('вoda', InputScript.cyrillic),
      ('αβγ', InputScript.unknown),
    ];
    for (final (text, script) in cases) {
      test('"$text" → ${script.name}', () {
        expect(detectInputScript(text), script);
      });
    }
  });

  group('special letters', () {
    test('Latin row', () {
      expect(latinSpecialLetters, ['š', 'đ', 'č', 'ć', 'ž']);
      for (final letter in latinSpecialLetters) {
        expect(detectInputScript(letter), InputScript.latin);
      }
    });

    test('Cyrillic row', () {
      expect(cyrillicSpecialLetters, ['ј', 'љ', 'њ', 'ђ', 'ћ', 'џ']);
      for (final letter in cyrillicSpecialLetters) {
        expect(detectInputScript(letter), InputScript.cyrillic);
        expect(Transliterator.toLatin(letter), isNot(letter));
      }
    });
  });
}
