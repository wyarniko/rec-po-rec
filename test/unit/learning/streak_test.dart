import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/learning/streak.dart';
import 'package:rec_po_rec/domain/model/answer_log_entry.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

import 'learning_fixtures.dart';

void main() {
  final now = DateTime(2026, 11, 28, 15);

  AnswerLogEntry answer(
    DateTime at, {
    LearningPhase phase = LearningPhase.review,
  }) =>
      AnswerLogEntry(at: at, card: production(voda), phase: phase, knew: true);

  DateTime daysAgo(int days, {int hour = 12}) =>
      DateTime(now.year, now.month, now.day - days, hour);

  test('no answers, no streak', () {
    final streak = Streak.fromLog(const [], now: now);

    expect(streak.current, 0);
    expect(streak.best, 0);
    expect(streak.practicedToday, false);
  });

  test('days in a row up to today', () {
    final log = [answer(daysAgo(2)), answer(daysAgo(1)), answer(daysAgo(0))];

    final streak = Streak.fromLog(log, now: now);

    expect(streak.current, 3);
    expect(streak.best, 3);
    expect(streak.practicedToday, true);
  });

  test('learning answers count as well as review', () {
    final log = [
      answer(daysAgo(1), phase: LearningPhase.learning),
      answer(daysAgo(0)),
    ];

    expect(Streak.fromLog(log, now: now).current, 2);
  });

  test('stays alive today until midnight if yesterday counted', () {
    final log = [answer(daysAgo(2)), answer(daysAgo(1))];

    final streak = Streak.fromLog(log, now: now);

    expect(streak.current, 2);
    expect(streak.practicedToday, false);
  });

  test('a missed day breaks it; the record stays', () {
    final log = [
      answer(daysAgo(9)),
      answer(daysAgo(8)),
      answer(daysAgo(7)),
      answer(daysAgo(6)),
      answer(daysAgo(2)),
      answer(daysAgo(0)),
    ];

    final streak = Streak.fromLog(log, now: now);

    expect(streak.current, 1);
    expect(streak.best, 4);
  });

  test('a streak ended before yesterday is over', () {
    final log = [answer(daysAgo(3)), answer(daysAgo(2))];

    final streak = Streak.fromLog(log, now: now);

    expect(streak.current, 0);
    expect(streak.best, 2);
  });

  test('selection alone does not count', () {
    final log = [
      answer(daysAgo(1)),
      answer(daysAgo(0), phase: LearningPhase.selection),
    ];

    final streak = Streak.fromLog(log, now: now);

    expect(streak.practicedToday, false);
    expect(streak.current, 1);
  });

  test('the day changes at local midnight', () {
    final log = [
      answer(DateTime(2026, 11, 27, 23, 59)),
      answer(DateTime(2026, 11, 28, 0, 1)),
    ];

    expect(Streak.fromLog(log, now: now).current, 2);
  });

  test('answers later than now are ignored', () {
    final log = [answer(daysAgo(-1)), answer(daysAgo(0))];

    expect(Streak.fromLog(log, now: now).current, 1);
  });
}
