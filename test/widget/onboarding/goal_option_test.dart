import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/features/onboarding/goal_option.dart';

void main() {
  test('offers 5 to 20 words a day', () {
    expect([for (final option in GoalOption.all) option.goal], [5, 10, 15, 20]);
  });

  test('tells how long the dictionary takes at the goal', () {
    expect(
      const GoalOption(5, '').pace(300),
      '300 слов — примерно за 2 месяца',
    );
    expect(
      const GoalOption(10, '').pace(300),
      '300 слов — примерно за 1 месяц',
    );
    expect(
      const GoalOption(15, '').pace(300),
      '300 слов — примерно за 3 недели',
    );
    expect(
      const GoalOption(20, '').pace(300),
      '300 слов — примерно за 2 недели',
    );
    expect(const GoalOption(10, '').pace(21), '21 слово — примерно за 3 дня');
  });

  test('says nothing for an empty dictionary', () {
    expect(const GoalOption(10, '').pace(0), isNull);
  });
}
