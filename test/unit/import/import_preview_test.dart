import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/import/import_preview.dart';
import 'package:rec_po_rec/domain/import/imported_word.dart';
import 'package:rec_po_rec/domain/import/word_import_parser.dart';
import 'package:rec_po_rec/domain/model/word.dart';

Word _existing(String serbian) =>
    Word(id: serbian, serbian: serbian, translation: 'тест', frequencyRank: 1);

ImportedWord _imported(String serbian, int line) =>
    ImportedWord(line: line, serbian: serbian, translation: 'тест');

void main() {
  final existing = [
    _existing('voda'),
    _existing('Dobar dan'),
    _existing('čab'),
  ];

  test('splits new words from those already there', () {
    final preview = ImportPreview.of([
      _imported('voda', 1),
      _imported('slovo', 2),
      _imported('ruka', 3),
    ], existing);
    expect(preview.newWords, [_imported('slovo', 2), _imported('ruka', 3)]);
    expect(preview.existingWords, [_imported('voda', 1)]);
    expect(preview.newCount, 2);
    expect(preview.existingCount, 1);
  });

  group('compares Serbian text', () {
    const cases = [
      ('VODA', true),
      ('dobar  dan', true),
      ('DOBAR DAN', true),
      ('čab', true),
      ('cab', false),
      ('vodax', false),
    ];
    for (final (serbian, isExisting) in cases) {
      test('$serbian ${isExisting ? 'exists' : 'is new'}', () {
        final preview = ImportPreview.of([_imported(serbian, 1)], existing);
        expect(preview.existingCount, isExisting ? 1 : 0);
        expect(preview.newCount, isExisting ? 0 : 1);
      });
    }
  });

  test('a word in either script of the file is the same word', () {
    final result = WordImportParser.parse('вода;вода\nДобар дан;привет');
    final preview = ImportPreview.of(result.words, existing);
    expect(preview.newCount, 0);
    expect(preview.existingCount, 2);
  });

  test('a word repeated in the file is new only once', () {
    final preview = ImportPreview.of([
      _imported('slovo', 1),
      _imported('Slovo', 2),
      _imported('slovo', 3),
    ], existing);
    expect(preview.newWords, [_imported('slovo', 1)]);
    expect(preview.existingWords, [
      _imported('Slovo', 2),
      _imported('slovo', 3),
    ]);
  });

  test('everything is new without existing words', () {
    final preview = ImportPreview.of([_imported('voda', 1)], const []);
    expect(preview.newCount, 1);
    expect(preview.existingCount, 0);
  });
}
