import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/russian_voice_text.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

void main() {
  test('replaces the letters Russian has not got', () {
    const expected = {
      'ј': 'й',
      'љ': 'ль',
      'њ': 'нь',
      'ћ': 'ч',
      'ђ': 'дж',
      'џ': 'дж',
    };

    for (final MapEntry(key: letter, value: russian) in expected.entries) {
      expect(RussianVoiceText.fromCyrillic(letter), russian, reason: letter);
    }
  });

  test('keeps upper case', () {
    expect(RussianVoiceText.fromCyrillic('ЈЉЊЋЂЏ'), 'ЙЛьНьЧДжДж');
  });

  test('keeps letters Russian has, spaces and other characters', () {
    expect(RussianVoiceText.fromCyrillic('Добар дан!'), 'Добар дан!');
    expect(RussianVoiceText.fromCyrillic('abc 12'), 'abc 12');
  });

  test('reads transliterated words', () {
    String read(String latin) =>
        RussianVoiceText.fromCyrillic(Transliterator.toCyrillic(latin));

    expect(read('injekcija'), 'инйекцийа');
    expect(read('stolica'), 'столица');
    expect(read('lj nj dž ć đ'), 'ль нь дж ч дж');
  });
}
