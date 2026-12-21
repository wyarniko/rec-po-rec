import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/script/serbian_order.dart';

List<String> _sorted(List<String> words, {bool cyrillic = false}) {
  final keys = {
    for (final word in words)
      word: SerbianOrder.keyOf(word, cyrillic: cyrillic),
  };

  return [...words]..sort(
    (first, second) => SerbianOrder.compareKeys(keys[first]!, keys[second]!),
  );
}

void main() {
  test('Latin letters go in the order of the Serbian alphabet', () {
    expect(
      _sorted([
        'žaba',
        'zima',
        'šuma',
        'sat',
        'đak',
        'dan',
        'ćao',
        'čaj',
        'cena',
      ]),
      ['cena', 'čaj', 'ćao', 'dan', 'đak', 'sat', 'šuma', 'zima', 'žaba'],
    );
  });

  test('lj, nj and dž are single letters', () {
    expect(_sorted(['ljubav', 'luk', 'lopta']), ['lopta', 'luk', 'ljubav']);
    expect(_sorted(['njegov', 'nula']), ['nula', 'njegov']);
    expect(_sorted(['džep', 'dva', 'đak']), ['dva', 'džep', 'đak']);
  });

  test('Cyrillic has its own order', () {
    // а б в г д ђ … ц: «v» comes third, not last.
    expect(_sorted(['cena', 'voda', 'dan'], cyrillic: true), [
      'voda',
      'dan',
      'cena',
    ]);
  });

  test('case does not matter', () {
    expect(_sorted(['Zdravo', 'dan', 'Ana']), ['Ana', 'dan', 'Zdravo']);
  });
}
