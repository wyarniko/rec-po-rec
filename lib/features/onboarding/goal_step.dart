import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/features/onboarding/choice_card.dart';
import 'package:rec_po_rec/features/onboarding/goal_option.dart';
import 'package:rec_po_rec/features/onboarding/onboarding_step_layout.dart';
import 'package:rec_po_rec/features/shell/info_note.dart';

/// Onboarding step 3: the daily goal, 5 to 20 new words; a guide, not a
/// limit.
class GoalStep extends StatelessWidget {
  const new({
    required this.selected,
    required this.onChanged,
    required this.onStart,
    super.key,
  });

  final int selected;

  final ValueChanged<int> onChanged;

  /// «Начать»: saves the onboarding.
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final words = AppStoreScope.of(context).catalog.words.length;
    final short = GoalOption(selected, '').shortDictionaryNote(words);

    return OnboardingStepLayout(
      title: 'Сколько новых слов запоминать в день?',
      message:
          'Это цель дня. Засчитывается слово, которое вы запомнили '
          'и отправили на повторение.',
      buttonLabel: 'Начать',
      onPressed: onStart,
      children: [
        _GoalOptions(selected: selected, onChanged: onChanged),
        ?short == null ? null : _ShortDictionary(short),
        const InfoNote(
          'Это ориентир, а не лимит: учить больше можно всегда. Просто '
          'помните, что каждое новое слово потом вернётся на повторение. '
          'Цель меняется в настройках.',
        ),
      ],
    );
  }
}

class _GoalOptions extends StatelessWidget {
  const new({required this.selected, required this.onChanged});

  final int selected;

  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return RadioGroup<int>(
      groupValue: selected,
      onChanged: _changed,
      child: Column(
        spacing: 10,
        children: [
          for (final option in GoalOption.all)
            ChoiceCard<int>(
              value: option.goal,
              selected: option.goal == selected,
              onSelected: onChanged,
              child: _GoalContent(
                option: option,
                selected: option.goal == selected,
              ),
            ),
        ],
      ),
    );
  }

  void _changed(int? goal) {
    if (goal != null) onChanged(goal);
  }
}

/// The number, its title and the words it makes in a week.
class _GoalContent extends StatelessWidget {
  const new({required this.option, required this.selected});

  final GoalOption option;

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Row(
      spacing: 12,
      children: [
        SizedBox(
          width: 44,
          child: Text(
            '${option.goal}',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: selected ? scheme.primary : scheme.onSurface,
            ),
          ),
        ),
        Expanded(
          child: _OptionTexts(title: option.title, subtitle: option.perWeek),
        ),
      ],
    );
  }
}

/// Title of an option with a line under it.
class _OptionTexts extends StatelessWidget {
  const new({required this.title, required this.subtitle});

  final String title;

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          title,
          style: theme.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
        Text(
          subtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// How soon the dictionary runs out at the chosen goal.
class _ShortDictionary extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
