import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/glass_surface.dart';
import 'package:rec_po_rec/domain/script/search_matcher.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_search_bar.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';
import 'package:rec_po_rec/features/dictionary/search_result_tile.dart';
import 'package:rec_po_rec/features/dictionary/section_label.dart';

/// Dictionary search (`docs/product/dictionary.md`, «Поиск»): in Latin,
/// Cyrillic and the translation, diacritics optional. Without a match it
/// offers to add an own word.
class WordSearchScreen extends StatefulWidget {
  const new({super.key});

  @override
  State<WordSearchScreen> createState() => _WordSearchScreenState();
}

class _WordSearchScreenState extends State<WordSearchScreen> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
              child: _QueryField(controller: _query),
            ),
            const _SearchHint(),
            Expanded(
              child: ListenableBuilder(
                listenable: _query,
                builder: (context, _) => _Results(query: _query.text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The search pill: back, the query field with focus, and clear.
class _QueryField extends StatelessWidget {
  const new({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    // A control, so glass; the back button inside is plain, never glass
    // on glass.
    return GlassSurface(
      blur: false,
      elevated: false,
      child: SizedBox(
        height: 56,
        child: Row(
          children: [
            const SizedBox(width: 4),
            IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.arrow_back),
              tooltip: 'Назад',
            ),
            Expanded(child: _QueryInput(controller: controller)),
            ListenableBuilder(
              listenable: controller,
              builder: (context, _) => controller.text.isEmpty
                  ? const SizedBox(width: 16)
                  : IconButton(
                      onPressed: controller.clear,
                      icon: const Icon(Icons.close),
                      tooltip: 'Очистить поиск',
                    ),
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}

class _QueryInput extends StatelessWidget {
  const new({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: true,
      textInputAction: TextInputAction.search,
      style: Theme.of(context).textTheme.bodyLarge
          ?.copyWith(fontSize: 17, fontWeight: FontWeight.w500),
      decoration: const InputDecoration.collapsed(
        hintText: DictionarySearchBar.hint,
      ),
    );
  }
}

class _SearchHint extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Icon(Icons.info_outline, size: 18, color: muted),
          Expanded(
            child: Text(
              'Ищет латиницей, кириллицей и по русскому переводу. '
              'Диакритика не обязательна: «c» найдёт и «č», и «ć».',
              style: TextStyle(fontSize: 13, height: 1.5, color: muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const new({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    if (query.trim().isEmpty) return const SizedBox.shrink();
    final matches = SearchMatcher.matches(
      AppStoreScope.of(context).catalog.words,
      query,
    );

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: matches.length + 2,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        if (index == 0) return _Count(count: matches.length);
        if (index > matches.length) return _AddOwnWord(query: query);

        return SearchResultTile(match: matches[index - 1]);
      },
    );
  }
}

class _Count extends StatelessWidget {
  const new({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return SectionLabel(
      count == 0
          ? 'Ничего не найдено'
          : 'Найдено ${RussianPlural.words(count)}',
      padding: const EdgeInsetsDirectional.only(start: 4),
    );
  }
}

/// «Нет нужного слова?» with «Добавить своё слово». A Latin query becomes
/// the Serbian text of the new word.
class _AddOwnWord extends StatelessWidget {
  const new({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final serbian = Transliterator.isCyrillic(query) ? '' : query.trim();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: AppPalette.of(context).surface2,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            spacing: 12,
            children: [
              const Text('Нет нужного слова?', style: TextStyle(fontSize: 15)),
              FilledButton.tonalIcon(
                onPressed: () => openNewWord(context, serbian: serbian),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(64, 48),
                  backgroundColor: scheme.primaryContainer,
                  foregroundColor: scheme.onPrimaryContainer,
                ),
                icon: const Icon(Icons.add),
                label: const Text('Добавить своё слово'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
