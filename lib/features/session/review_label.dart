import 'package:rec_po_rec/features/session/wait_text.dart';

/// Label of a review card: the how-manyth review it is and how long ago the
/// card was answered last — «2-й раз · прошло 3 ч».
String reviewLabel(
  int number, {
  required DateTime now,
  DateTime? lastAnsweredAt,
}) {
  final times = '$number-й раз';
  final last = lastAnsweredAt;
  if (last == null) return times;

  return '$times · прошло ${waitText(now.difference(last))}';
}
