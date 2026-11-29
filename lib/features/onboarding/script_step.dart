import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/rec_po_rec_app.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/features/onboarding/choice_card.dart';
import 'package:rec_po_rec/features/onboarding/onboarding_step_layout.dart';
import 'package:rec_po_rec/features/shell/info_note.dart';

/// Onboarding step 1: what the app is, in a line, and which script shows
/// Serbian words. Each option shows the word voda in that script.
class ScriptStep extends StatelessWidget {
  const new({
    required this.selected,
    required this.onChanged,
    required this.onNext,
    super.key,
  });

  /// The sample word with its stressed vowel: vòda.
  static const sampleWord = 'voda';
  static const sampleStress = 1;

  final ScriptMode selected;

  final ValueChanged<ScriptMode> onChanged;

  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return OnboardingStepLayout(
      lead: const _About(),
      title: 'Каким письмом показывать слова?',
      message:
          'В Сербии пишут и латиницей, и кириллицей. '
          'Поменять можно в любой момент в настройках.',
      buttonLabel: 'Дальше',
      onPressed: onNext,
      children: [
        _ScriptOptions(selected: selected, onChanged: onChanged),
        const InfoNote(
          'Отвечать с клавиатуры можно любым письмом — проверка поймёт оба.',
        ),
      ],
    );
  }
}

/// «Reč po reč» and what it is.
class _About extends StatelessWidget {
  const new();

  /// The line about the product (`docs/product/overview.md`).
  static const line =
      'Сербские слова для тех, кто говорит по-русски. '
      'Бесплатно, без рекламы и без интернета.';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text(
          RecPoRecApp.title,
          style: TextStyle(
            fontFamily: AppTheme.serbianFontFamily,
            fontSize: 32,
            fontWeight: FontWeight.w600,
            height: 1.2,
            color: theme.colorScheme.primary,
          ),
        ),
        Text(
          line,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ScriptOptions extends StatelessWidget {
  const new({required this.selected, required this.onChanged});

  static const List<(ScriptMode, String, String)> _options = [
    (
      ScriptMode.both,
      'Латиница и кириллица',
      'Латиница крупно, кириллица строкой ниже',
    ),
    (
      ScriptMode.latinOnly,
      'Только латиница',
      'Как на вывесках, в банке и в документах',
    ),
    (
      ScriptMode.cyrillicOnly,
      'Только кириллица',
      'Читать легче, но латиницу придётся учить отдельно',
    ),
  ];

  final ScriptMode selected;

  final ValueChanged<ScriptMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return RadioGroup<ScriptMode>(
      groupValue: selected,
      onChanged: _changed,
      child: Column(
        spacing: 12,
        children: [
          for (final (script, title, subtitle) in _options)
            ChoiceCard<ScriptMode>(
              value: script,
              selected: script == selected,
              onSelected: onChanged,
              padding: const EdgeInsets.fromLTRB(16, 18, 18, 18),
              child: _ScriptOption(
                script: script,
                title: title,
                subtitle: subtitle,
              ),
            ),
        ],
      ),
    );
  }

  void _changed(ScriptMode? script) {
    if (script != null) onChanged(script);
  }
}

class _ScriptOption extends StatelessWidget {
  const new({
    required this.script,
    required this.title,
    required this.subtitle,
  });

  final ScriptMode script;

  final String title;

  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        Expanded(
          child: _OptionTexts(
            title: title,
            subtitle: subtitle,
            recommended: script == ScriptMode.both,
          ),
        ),
        ExcludeSemantics(
          child: SerbianWordText(
            ScriptStep.sampleWord,
            script: script,
            stressIndex: ScriptStep.sampleStress,
            size: SerbianTextSize.title,
          ),
        ),
      ],
    );
  }
}

class _OptionTexts extends StatelessWidget {
  const new({
    required this.title,
    required this.subtitle,
    required this.recommended,
  });

  final String title;

  final String subtitle;

  /// Shows «Советуем».
  final bool recommended;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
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
        if (recommended) const _RecommendedBadge(),
      ],
    );
  }
}

/// «Советуем» under the recommended option.
class _RecommendedBadge extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Text(
            'Советуем',
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
