/// Days for the daily goal, the streak and the forecast change at local
/// midnight (`docs/product/learning.md`, «Серия»).
library;

/// Local midnight that starts the day of [moment], or the day [plusDays]
/// days later; correct across daylight saving changes.
DateTime startOfLocalDay(DateTime moment, {int plusDays = 0}) {
  final local = moment.toLocal();

  return DateTime(local.year, local.month, local.day + plusDays);
}

/// Number of the local day of [moment]; consecutive days differ by one.
int localDayNumber(DateTime moment) {
  final local = moment.toLocal();
  final asUtc = DateTime.utc(local.year, local.month, local.day);

  return asUtc.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
}
