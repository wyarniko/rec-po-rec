import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/app/ready_speech_table.dart';

const _voda = ReadyRecording(
  file: 'voda.ogg',
  voice: 'sr-RS-Chirp3-HD-Kore',
  check: StressCheck.checked,
);

void main() {
  test('reads recordings by their Latin text', () {
    final table = ReadySpeechTable.parse(
      '${ReadySpeechTable.header}\n'
      'voda\tvoda.ogg\tsr-RS-Chirp3-HD-Kore\tchecked\n'
      'Dobar dan\tdobar-dan.ogg\tsr-RS-Chirp3-HD-Puck\tstress-unchecked\n',
    );

    expect(table, {
      'voda': _voda,
      'Dobar dan': const ReadyRecording(
        file: 'dobar-dan.ogg',
        voice: 'sr-RS-Chirp3-HD-Puck',
        check: StressCheck.unchecked,
      ),
    });
  });

  test('reads Windows line ends and spaces around fields', () {
    final table = ReadySpeechTable.parse(
      '${ReadySpeechTable.header}\r\n'
      ' voda \t voda.ogg\tsr-RS-Chirp3-HD-Kore\tchecked \r\n',
    );

    expect(table, {'voda': _voda});
  });

  test('skips lines that do not fit', () {
    final table = ReadySpeechTable.parse(
      [
        ReadySpeechTable.header,
        'voda\tvoda.ogg\tsr-RS-Chirp3-HD-Kore\tchecked',
        '',
        'kuća\tkuca.ogg\tsr-RS-Chirp3-HD-Kore',
        'kuća\tkuca.ogg\tsr-RS-Chirp3-HD-Kore\tmaybe',
        '\tkuca.ogg\tsr-RS-Chirp3-HD-Kore\tchecked',
        'kuća\t\tsr-RS-Chirp3-HD-Kore\tchecked',
        'kuća\t../kuca.ogg\tsr-RS-Chirp3-HD-Kore\tchecked',
        'kuća\t${r'sub\kuca.ogg'}\tsr-RS-Chirp3-HD-Kore\tchecked',
        'kuća\t.kuca.ogg\tsr-RS-Chirp3-HD-Kore\tchecked',
        'kuća\tkuca.ogg\tsr-RS-Chirp3-HD-Kore\tchecked\textra',
      ].join('\n'),
    );

    expect(table, {'voda': _voda});
  });

  test('keeps the first recording of a text', () {
    final table = ReadySpeechTable.parse(
      'voda\tvoda.ogg\tsr-RS-Chirp3-HD-Kore\tchecked\n'
      'voda\tvoda-2.ogg\tsr-RS-Chirp3-HD-Puck\tchecked\n',
    );

    expect(table, {'voda': _voda});
  });

  test('an empty table has no recordings', () {
    expect(ReadySpeechTable.parse(''), isEmpty);
    expect(ReadySpeechTable.parse(ReadySpeechTable.header), isEmpty);
  });
}
