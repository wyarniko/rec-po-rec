import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/import/imported_word.dart';
import 'package:rec_po_rec/domain/import/word_import_error.dart';
import 'package:rec_po_rec/domain/import/word_import_parser.dart';
import 'package:rec_po_rec/domain/model/example.dart';

ImportedWord _word(
  String serbian,
  String translation, {
  int line = 1,
  Example? example,
}) => ImportedWord(
  line: line,
  serbian: serbian,
  translation: translation,
  example: example,
);

void main() {
  group('a line becomes a word', () {
    final cases = [
      ('voda;вода', _word('voda', 'вода')),
      ('  voda  ;  вода  ', _word('voda', 'вода')),
      ('Dobar   dan;добрый  день', _word('Dobar dan', 'добрый день')),
      ('вода;вода', _word('voda', 'вода')),
      ('Добар дан;добрый день', _word('Dobar dan', 'добрый день')),
      ('инјекција;укол', _word('injekcija', 'укол')),
      ('ЉАБ;тест', _word('LJAB', 'тест')),
      ('c\u030Cab;тест', _word('čab', 'тест')),
      ('"voda";"вода"', _word('voda', 'вода')),
      (' " voda " ; вода', _word('voda', 'вода')),
      ('"voda; ruka";вода, рука', _word('voda; ruka', 'вода, рука')),
      ('"a ""b""";тест', _word('a "b"', 'тест')),
      ('a"b;тест', _word('a"b', 'тест')),
      ('voda;вода;', _word('voda', 'вода')),
      ('voda;вода;;', _word('voda', 'вода')),
      (
        'voda;вода;Dobar dan;добрый день',
        _word(
          'voda',
          'вода',
          example: const Example(serbian: 'Dobar dan', russian: 'добрый день'),
        ),
      ),
      (
        'вода;вода; Добар дан ;добрый день',
        _word(
          'voda',
          'вода',
          example: const Example(serbian: 'Dobar dan', russian: 'добрый день'),
        ),
      ),
    ];
    for (final (line, word) in cases) {
      test(line, () {
        final result = WordImportParser.parse(line);
        expect(result.errors, isEmpty);
        expect(result.words, [word]);
      });
    }
  });

  group('a line fails', () {
    const cases = [
      ('voda', WordImportErrorReason.fieldCount),
      ('a;b;c;d;e', WordImportErrorReason.fieldCount),
      ('voda;вода;abc', WordImportErrorReason.incompleteExample),
      ('voda;вода;;abc', WordImportErrorReason.incompleteExample),
      ('voda;вода;abc;', WordImportErrorReason.incompleteExample),
      (';вода', WordImportErrorReason.missingSerbian),
      ('  ;вода', WordImportErrorReason.missingSerbian),
      ('voda;', WordImportErrorReason.missingTranslation),
      ('voda; ""', WordImportErrorReason.missingTranslation),
      ('мышь;мышь', WordImportErrorReason.nonSerbianLetters),
      ('йод;тест', WordImportErrorReason.nonSerbianLetters),
      ('voda;вода;мышь;мышь', WordImportErrorReason.nonSerbianLetters),
      ('vo\uFFFDda;вода', WordImportErrorReason.invalidEncoding),
    ];
    for (final (line, reason) in cases) {
      test('$line → ${reason.name}', () {
        final result = WordImportParser.parse(line);
        expect(result.words, isEmpty);
        expect(result.errors, [
          WordImportError(line: 1, reason: reason, text: line),
        ]);
      });
    }
  });

  group('a file', () {
    test('skips empty lines and keeps line numbers', () {
      final result = WordImportParser.parse(
        'voda;вода\n\n   \nruka;рука\nslovo\n',
      );
      expect(result.words, [
        _word('voda', 'вода'),
        _word('ruka', 'рука', line: 4),
      ]);
      expect(result.errors, [
        const WordImportError(
          line: 5,
          reason: WordImportErrorReason.fieldCount,
          text: 'slovo',
        ),
      ]);
    });

    test('accepts Windows and old Mac line breaks', () {
      final result = WordImportParser.parse(
        'voda;вода\r\nruka;рука\rslovo;буква',
      );
      expect([for (final word in result.words) word.line], [1, 2, 3]);
    });

    test('drops a byte order mark', () {
      final result = WordImportParser.parse('\uFEFFvoda;вода');
      expect(result.words, [_word('voda', 'вода')]);
    });

    test('is empty when blank', () {
      final result = WordImportParser.parse(' \n\n');
      expect(result.words, isEmpty);
      expect(result.errors, isEmpty);
    });
  });

  group('parseBytes', () {
    test('reads UTF-8', () {
      final result = WordImportParser.parseBytes(utf8.encode('вода;вода'));
      expect(result.words, [_word('voda', 'вода')]);
    });

    test('drops a UTF-8 byte order mark', () {
      final bytes = [0xEF, 0xBB, 0xBF, ...utf8.encode('voda;вода')];
      expect(WordImportParser.parseBytes(bytes).words, [_word('voda', 'вода')]);
    });

    test('reports lines that are not UTF-8', () {
      final bytes = [
        ...utf8.encode('voda;вода\n'),
        ...[0xE2, 0xF0, 0xE4, 0xE0, 0x3B, 0x76],
      ];
      final result = WordImportParser.parseBytes(bytes);
      expect(result.words, [_word('voda', 'вода')]);
      expect(result.errors.single.line, 2);
      expect(
        result.errors.single.reason,
        WordImportErrorReason.invalidEncoding,
      );
    });
  });
}
