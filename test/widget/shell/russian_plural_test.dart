import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

void main() {
  test('picks the form that agrees with the number', () {
    expect(wordsText(0), '0 слов');
    expect(wordsText(1), '1 слово');
    expect(wordsText(2), '2 слова');
    expect(wordsText(4), '4 слова');
    expect(wordsText(5), '5 слов');
    expect(wordsText(11), '11 слов');
    expect(wordsText(14), '14 слов');
    expect(wordsText(21), '21 слово');
    expect(wordsText(22), '22 слова');
    expect(wordsText(111), '111 слов');
    expect(wordsText(121), '121 слово');
  });

  test('days', () {
    expect(daysText(1), '1 день');
    expect(daysText(3), '3 дня');
    expect(daysText(12), '12 дней');
  });
}
