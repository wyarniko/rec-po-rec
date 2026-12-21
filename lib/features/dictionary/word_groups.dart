import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/domain/learning/local_day.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/domain/script/serbian_order.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/word_sort.dart';

/// Words of a list under a caption, or without one.
typedef WordGroup = ({String? title, List<Word> words});

/// Orders words of a list and sorts them into the groups it shows.
abstract final class WordGroups {
  /// How many days ahead «В ближайшие 7 дней» reaches.
  static const _week = 7;

  /// Groups of [words], which are already in the order of the dictionary
  /// or of the alphabet; only the order by the next review has several.
  static List<WordGroup> of(AppStore store, List<Word> words, WordSort sort) =>
      sort == WordSort.nextReview
      ? _byReview(store, words)
      : [(title: null, words: words)];

  /// [words] by the Serbian alphabet of the script. Takes milliseconds for
  /// the whole dictionary: keep the result between frames.
  static List<Word> alphabetical(List<Word> words, {required bool cyrillic}) {
    final keyed = [
      for (final word in words)
        (word, SerbianOrder.keyOf(word.serbian, cyrillic: cyrillic)),
    ]..sort((first, second) => SerbianOrder.compareKeys(first.$2, second.$2));

    return [for (final (word, _) in keyed) word];
  }

  /// «Сегодня · 9», «Завтра · 14», «В ближайшие 7 дней · 30», «Позже · 33».
  static List<WordGroup> _byReview(AppStore store, List<Word> words) {
    final timed = [
      for (final word in words) (word, store.nextReviewOf(word.id)),
    ]..sort((first, second) => _byTime(first.$2, second.$2));
    final groups = <String, List<Word>>{};
    for (final (word, dueAt) in timed) {
      (groups[_dayOf(dueAt, store.now())] ??= []).add(word);
    }

    return [
      for (final MapEntry(:key, :value) in groups.entries)
        (title: '$key · ${value.length}', words: value),
    ];
  }

  static String _dayOf(DateTime? dueAt, DateTime now) {
    if (dueAt == null) return 'Позже';
    final days = localDayNumber(dueAt) - localDayNumber(now);
    if (days <= 0) return 'Сегодня';
    if (days == 1) return 'Завтра';

    return days <= _week ? 'В ближайшие 7 дней' : 'Позже';
  }

  /// Words without a time go last.
  static int _byTime(DateTime? first, DateTime? second) {
    if (first == null || second == null) {
      return (first == null ? 1 : 0) - (second == null ? 1 : 0);
    }

    return first.compareTo(second);
  }
}
