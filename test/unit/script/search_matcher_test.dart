import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/search_match.dart';
import 'package:rec_po_rec/domain/script/search_matcher.dart';

Word _word(String serbian, String translation, int rank) => Word(
  id: serbian,
  serbian: serbian,
  translation: translation,
  frequencyRank: rank,
);

final Word _voda = _word('voda', 'вода', 1);
final Word _ruka = _word('ruka', 'рука', 2);
final Word _ponos = _word('ponos', 'гордость', 3);
final Word _slovo = _word('slovo', 'буква', 4);
final Word _stolica = _word('stolica', 'стул', 5);
final Word _pisati = _word('pisati', 'писать', 6);
final Word _napisati = _word('napisati', 'написать', 7);
final Word _dobarDan = _word('Dobar dan', 'добрый день', 8);
final Word _injekcija = _word('injekcija', 'укол, инъекция', 9);
final Word _vodaAbc = _word('voda abc', 'тест', 0);
final Word _cabc = _word('čabc', 'тест', 20);
final Word _dab = _word('đab', 'тест', 21);
final Word _dzab = _word('džab', 'тест', 22);
final Word _djab = _word('djab', 'тест', 23);
final Word _ljabc = _word('ljabc', 'ёж', 24);
final Word _anjo = _word('anjo', 'еж', 25);

final List<Word> _words = [
  _anjo,
  _ljabc,
  _djab,
  _dzab,
  _dab,
  _cabc,
  _vodaAbc,
  _injekcija,
  _dobarDan,
  _napisati,
  _pisati,
  _stolica,
  _slovo,
  _ponos,
  _ruka,
  _voda,
];

List<String> _found(String query) => [
  for (final word in SearchMatcher.search(_words, query)) word.serbian,
];

void main() {
  group('search', () {
    final cases = [
      ('', <Word>[]),
      ('   ', <Word>[]),
      ('voda', [_voda, _vodaAbc]),
      ('VODA', [_voda, _vodaAbc]),
      ('вода', [_voda, _vodaAbc]),
      ('вод', [_vodaAbc, _voda]),
      ('pisati', [_pisati, _napisati]),
      ('pis', [_pisati, _napisati]),
      ('p', [_ponos, _pisati, _napisati]),
      ('dan', [_dobarDan]),
      ('dobar dan', [_dobarDan]),
      ('  DOBAR   DAN ', [_dobarDan]),
      ('добар', [_dobarDan]),
      ('стул', [_stolica]),
      ('Гордость', [_ponos]),
      ('бук', [_slovo]),
      ('инъекция', [_injekcija]),
      ('укол', [_injekcija]),
      ('инјекција', [_injekcija]),
      ('injekcija', [_injekcija]),
      ('еж', [_ljabc, _anjo]),
      ('ёж', [_ljabc, _anjo]),
      ('cabc', [_cabc]),
      ('čabc', [_cabc]),
      ('ЧАБЦ', [_cabc]),
      ('dab', [_dab, _djab]),
      ('djab', [_dab, _djab]),
      ('đab', [_dab, _djab]),
      ('ђаб', [_dab, _djab]),
      ('dzab', [_dzab]),
      ('џаб', [_dzab]),
      ('љаб', [_ljabc]),
      ('xyz', <Word>[]),
    ];
    for (final (query, words) in cases) {
      test('"$query"', () {
        expect(_found(query), [for (final word in words) word.serbian]);
      });
    }
  });

  group('ranking', () {
    test('an exact match goes before a more frequent word start', () {
      expect(_vodaAbc.frequencyRank, lessThan(_voda.frequencyRank));
      expect(_found('voda'), ['voda', 'voda abc']);
    });

    test('a word start goes before a match inside a word', () {
      expect(_pisati.frequencyRank, lessThan(_napisati.frequencyRank));
      final rare = _word('pisatix', 'тест', 100);
      expect(SearchMatcher.search([_napisati, rare], 'pisati'), [
        rare,
        _napisati,
      ]);
    });

    test('equal matches go from frequent to rare', () {
      final words = [_word('abx', 'тест', 3), _word('aby', 'тест', 1)];
      expect(
        [for (final word in SearchMatcher.search(words, 'ab')) word.serbian],
        ['aby', 'abx'],
      );
    });
  });

  group('match', () {
    final cases = [
      (_napisati, 'pis', SearchField.serbian, SearchRank.contains, (2, 5)),
      (_dobarDan, 'dan', SearchField.serbian, SearchRank.wordStart, (6, 9)),
      (_voda, 'voda', SearchField.serbian, SearchRank.exact, (0, 4)),
      (_slovo, 'бук', SearchField.translation, SearchRank.wordStart, (0, 3)),
      (
        _injekcija,
        'инъекция',
        SearchField.translation,
        SearchRank.exact,
        (6, 14),
      ),
      (_injekcija, 'кол', SearchField.translation, SearchRank.contains, (1, 4)),
      (_dab, 'ab', SearchField.serbian, SearchRank.contains, (1, 3)),
      (_djab, 'd', SearchField.serbian, SearchRank.wordStart, (0, 2)),
      (_djab, 'ab', SearchField.serbian, SearchRank.contains, (2, 4)),
      (_cabc, 'cab', SearchField.serbian, SearchRank.wordStart, (0, 3)),
      (_ljabc, 'ё', SearchField.translation, SearchRank.wordStart, (0, 1)),
    ];
    for (final (word, query, field, rank, (start, end)) in cases) {
      test('"$query" in ${word.serbian}', () {
        expect(
          SearchMatcher.match(word, query),
          SearchMatch(
            word: word,
            field: field,
            rank: rank,
            range: (start: start, end: end),
          ),
        );
      });
    }

    test('nothing for a word that does not match', () {
      expect(SearchMatcher.match(_voda, 'ruka'), isNull);
      expect(SearchMatcher.match(_voda, ''), isNull);
    });

    test('Serbian text wins over the translation on equal rank', () {
      expect(SearchMatcher.match(_voda, 'вода')?.field, SearchField.serbian);
    });

    test('matches lists the same words as search', () {
      final matches = SearchMatcher.matches(_words, 'p');
      expect([
        for (final found in matches) found.word,
      ], SearchMatcher.search(_words, 'p'));
      expect(
        [for (final found in matches) found.rank],
        [SearchRank.wordStart, SearchRank.wordStart, SearchRank.contains],
      );
    });
  });

  group('cyrillicRange', () {
    final cases = [
      (_ljabc, 'abc', (1, 4)),
      (_ljabc, 'l', (0, 1)),
      (_ljabc, 'lja', (0, 2)),
      (_anjo, 'n', (1, 2)),
      (_anjo, 'jo', (1, 3)),
      (_injekcija, 'jek', (2, 5)),
      (_dobarDan, 'dan', (6, 9)),
    ];
    for (final (word, query, (start, end)) in cases) {
      test('"$query" in ${word.serbian}', () {
        expect(SearchMatcher.match(word, query)?.cyrillicRange, (
          start: start,
          end: end,
        ));
      });
    }

    test('null when the translation matched', () {
      expect(SearchMatcher.match(_slovo, 'бук')?.cyrillicRange, isNull);
    });
  });
}
