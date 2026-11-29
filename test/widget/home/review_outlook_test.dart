import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/card_progress.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/home/review_outlook.dart';
import 'package:rec_po_rec/features/home/time_until.dart';

import '../shell/shell_test_support.dart';

void main() {
  test('counts due words and the next wave within an hour', () async {
    final store = await testStore(
      progress: [
        card('voda', LearningState.reviewing, dueAt: testNow),
        card(
          'ruka',
          LearningState.reviewing,
          dueAt: testNow.add(const Duration(hours: 2)),
        ),
        card(
          'dobar-dan',
          LearningState.reviewing,
          dueAt: testNow.add(const Duration(hours: 2, minutes: 30)),
        ),
      ],
    );

    final outlook = ReviewOutlook.fromStore(store);

    expect(outlook.dueWords, 1);
    expect(outlook.nextAt, testNow.add(const Duration(hours: 2)));
    expect(outlook.nextWords, 2);
  });

  test('a word in both directions counts once', () async {
    final store = await testStore(
      settings: const AppSettings(
        onboardingCompleted: true,
        reviewDirection: DirectionMode.both,
      ),
      progress: [
        for (final direction in Direction.values)
          CardProgress(
            key: CardKey('voda', direction),
            state: LearningState.reviewing,
            dueAt: testNow,
          ),
      ],
    );

    expect(ReviewOutlook.fromStore(store).dueWords, 1);
  });

  test(
    'words outside the selected categories wait unless all review',
    () async {
      final progress = [card('slovo', LearningState.reviewing, dueAt: testNow)];

      final selected = await testStore(progress: progress);
      final all = await testStore(
        settings: const AppSettings(
          onboardingCompleted: true,
          reviewAllCategories: true,
        ),
        progress: progress,
      );

      expect(ReviewOutlook.fromStore(selected).dueWords, 0);
      expect(ReviewOutlook.fromStore(all).dueWords, 1);
    },
  );

  test('time until is rounded to minutes, hours or days', () {
    expect(timeUntilText(const Duration(seconds: 10)), 'через 1 минуту');
    expect(timeUntilText(const Duration(minutes: 25)), 'через 25 минут');
    expect(timeUntilText(const Duration(hours: 3)), 'через 3 часа');
    expect(timeUntilText(const Duration(hours: 49)), 'через 2 дня');
  });
}
