import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/features/browse/browse_category_picker.dart';
import 'package:rec_po_rec/features/browse/browse_options.dart';
import 'package:rec_po_rec/features/browse/browse_screen.dart';
import 'package:rec_po_rec/features/browse/browse_side.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';
import 'package:rec_po_rec/features/dictionary/screen_back_button.dart';
import 'package:rec_po_rec/features/dictionary/section_label.dart';
import 'package:rec_po_rec/features/dictionary/word_state_labels.dart';

/// Setup of «Пролистать»: which states, which side first, whether to open
/// the translation at once and speak the word, which categories (the ones
/// chosen for study by default). Browsing does not touch progress,
/// statistics or the streak.
class BrowseSetupScreen extends StatefulWidget {
  const new({this.states, this.categoryIds, super.key});

  /// States ticked at the start; all of them when `null`.
  final Set<LearningState>? states;

  /// Categories ticked at the start; those chosen for study when `null`.
  final Set<String>? categoryIds;

  @override
  State<BrowseSetupScreen> createState() => _BrowseSetupScreenState();
}

class _BrowseSetupScreenState extends State<BrowseSetupScreen> {
  BrowseOptions? _options;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final options =
        _options ??
        BrowseOptions.defaults(
          store.settings,
          states: widget.states,
          categoryIds: widget.categoryIds,
        );
    final count = options.wordsFrom(store).length;

    return Scaffold(
      appBar: AppBar(
        leading: const ScreenBackButton.close(),
        titleSpacing: 0,
        title: const Text('Пролистать'),
      ),
      body: _Options(options: options, onChanged: _update),
      bottomNavigationBar: _StartBar(
        count: count,
        onStart: count == 0 ? null : () => _start(options),
      ),
    );
  }

  void _update(BrowseOptions options) => setState(() => _options = options);

  Future<void> _start(BrowseOptions options) {
    final words = options.wordsFrom(AppStoreScope.read(context));

    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BrowseScreen(words: words, options: options),
      ),
    );
  }
}

class _Options extends StatelessWidget {
  const new({required this.options, required this.onChanged});

  final BrowseOptions options;

  final ValueChanged<BrowseOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        const _Notice(),
        _Section(
          label: 'Какие слова показывать',
          child: _StateChips(options: options, onChanged: onChanged),
        ),
        _Section(
          label: 'Первой видна сторона',
          child: _SideChoice(options: options, onChanged: onChanged),
        ),
        _Section(
          label: 'Показ',
          child: _ShowSwitches(options: options, onChanged: onChanged),
        ),
        _Section(
          label: 'Категории',
          child: _CategoriesTile(options: options, onChanged: onChanged),
        ),
      ],
    );
  }
}

class _Notice extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: AppPalette.of(context).surface2,
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Icon(Icons.info_outline, color: scheme.onSurfaceVariant),
            const Expanded(
              child: Text(
                'Просмотр карточек без оценки. На прогресс, статистику и '
                'серию не влияет.',
                style: TextStyle(fontSize: 15, height: 1.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const new({required this.label, required this.child});

  final String label;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          SectionLabel(
            label,
            padding: const EdgeInsetsDirectional.only(start: 4),
          ),
          child,
        ],
      ),
    );
  }
}

class _StateChips extends StatelessWidget {
  const new({required this.options, required this.onChanged});

  final BrowseOptions options;

  final ValueChanged<BrowseOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final state in LearningState.values)
          _StateChip(
            label: WordStateLabels.of(state),
            selected: options.states.contains(state),
            onSelected: (selected) => onChanged(
              options.copyWith(states: _toggled(state, selected: selected)),
            ),
          ),
      ],
    );
  }

  Set<LearningState> _toggled(LearningState state, {required bool selected}) =>
      selected
      ? {...options.states, state}
      : ({...options.states}..remove(state));
}

/// Chip of the design: white with a hairline; tonal with a check when on,
/// not the dark plum of a main button (UX audit, B2).
class _StateChip extends StatelessWidget {
  const new({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;

  final bool selected;

  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return FilterChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: selected ? scheme.onSecondaryContainer : scheme.onSurface,
        ),
      ),
      selected: selected,
      onSelected: onSelected,
      showCheckmark: true,
      checkmarkColor: scheme.onSecondaryContainer,
      selectedColor: scheme.secondaryContainer,
      backgroundColor: scheme.surfaceContainerLowest,
      side: selected
          ? BorderSide.none
          : BorderSide(color: AppPalette.of(context).outline),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    );
  }
}

class _SideChoice extends StatelessWidget {
  const new({required this.options, required this.onChanged});

  final BrowseOptions options;

  final ValueChanged<BrowseOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<BrowseSide>(
      segments: const [
        ButtonSegment(value: BrowseSide.serbian, label: Text('Сербская')),
        ButtonSegment(value: BrowseSide.russian, label: Text('Русская')),
      ],
      selected: {options.firstSide},
      showSelectedIcon: false,
      onSelectionChanged: (selected) =>
          onChanged(options.copyWith(firstSide: selected.first)),
    );
  }
}

class _ShowSwitches extends StatelessWidget {
  const new({required this.options, required this.onChanged});

  final BrowseOptions options;

  final ValueChanged<BrowseOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    final canSpeak = SpeechScope.of(context).isAvailable;

    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SwitchListTile(
            value: options.revealImmediately,
            title: const Text('Раскрывать перевод сразу'),
            subtitle: const Text('Иначе — по нажатию на карточку'),
            onChanged: (value) =>
                onChanged(options.copyWith(revealImmediately: value)),
          ),
          if (canSpeak) ...[
            Divider(height: 1, color: AppPalette.of(context).outline),
            SwitchListTile(
              value: options.autoSpeak,
              title: const Text('Озвучивать при показе'),
              subtitle: const Text('Слово звучит, как только появится'),
              onChanged: (value) =>
                  onChanged(options.copyWith(autoSpeak: value)),
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoriesTile extends StatelessWidget {
  const new({required this.options, required this.onChanged});

  final BrowseOptions options;

  final ValueChanged<BrowseOptions> onChanged;

  @override
  Widget build(BuildContext context) {
    final categories = AppStoreScope.of(context).catalog.categories;
    final chosen = [
      for (final category in categories)
        if (options.categoryIds.contains(category.id)) category.title,
    ];

    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        minTileHeight: 64,
        title: Text(
          chosen.isEmpty
              ? 'Категории не выбраны'
              : 'Выбрано: ${RussianPlural.categories(chosen.length)}',
        ),
        subtitle: chosen.isEmpty ? null : Text(chosen.join(', ')),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _choose(context),
      ),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final ids = await BrowseCategoryPicker.show(
      context,
      selected: options.categoryIds,
    );
    if (ids != null) onChanged(options.copyWith(categoryIds: ids));
  }
}

class _StartBar extends StatelessWidget {
  const new({required this.count, required this.onStart});

  final int count;

  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            if (count == 0)
              const Center(
                child: MutedText(
                  'Под условия не подходит ни одно слово',
                  fontSize: 14,
                ),
              ),
            FilledButton.icon(
              onPressed: onStart,
              icon: const Icon(Icons.play_arrow),
              label: Text(
                count == 0
                    ? 'Листать'
                    : 'Листать · ${RussianPlural.words(count)}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
