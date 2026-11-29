import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/features/onboarding/goal_option.dart';

void main() {
  test('offers 5 to 20 words a day', () {
    expect([for (final option in GoalOption.all) option.goal], [5, 10, 15, 20]);
  });

  test('every goal tells its own words a week', () {
    expect(
      [for (final option in GoalOption.all) option.perWeek],
      [
        '35 слов в неделю',
        '70 слов в неделю',
        '105 слов в неделю',
        '140 слов в неделю',
      ],
    );
    expect(const GoalOption(3, '').perWeek, '21 слово в неделю');
  });

  test('a dictionary shorter than a week of the goal is noted', () {
    expect(
      const GoalOption(10, '').shortDictionaryNote(18),
      'В словаре пока 18 слов: при цели 10 их хватит на 2 дня.',
    );
    expect(
      const GoalOption(20, '').shortDictionaryNote(18),
      'В словаре пока 18 слов: при цели 20 их хватит на 1 день.',
    );
    expect(
      const GoalOption(5, '').shortDictionaryNote(1),
      'В словаре пока 1 слово: при цели 5 его хватит на 1 день.',
    );
  });

  test('says nothing more when the dictionary lasts a week or is empty', () {
    expect(const GoalOption(10, '').shortDictionaryNote(70), isNull);
    expect(const GoalOption(10, '').shortDictionaryNote(300), isNull);
    expect(const GoalOption(10, '').shortDictionaryNote(0), isNull);
  });
}
