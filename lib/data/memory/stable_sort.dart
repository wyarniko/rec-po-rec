/// Sorting that keeps the original order of equal elements, the way SQLite
/// orders rows by a key and then by `rowid`. `List.sort` is not stable.
extension StableSort<T> on Iterable<T> {
  List<T> sortedStably(Comparator<T> compare) {
    final indexed = [...this.indexed]
      ..sort((left, right) {
        final order = compare(left.$2, right.$2);

        return order == 0 ? left.$1.compareTo(right.$1) : order;
      });

    return [for (final (_, element) in indexed) element];
  }
}
