import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/glass_surface.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/script/search_matcher.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_search_bar.dart';
import 'package:rec_po_rec/features/dictionary/filter_pill.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';
import 'package:rec_po_rec/features/dictionary/search_result_tile.dart';
import 'package:rec_po_rec/features/dictionary/search_scope.dart';
import 'package:rec_po_rec/features/dictionary/section_label.dart';
import 'package:rec_po_rec/features/dictionary/sliver_panel_list.dart';

/// Dictionary search (`docs/product/dictionary.md`, «Поиск»): in Latin,
/// Cyrillic and the translation, diacritics optional; in the whole
/// dictionary, in one category, or only among started or new words. It
/// offers to add an own word when the needed one is missing.
class WordSearchScreen extends StatefulWidget {
  const new({this.categoryId, super.key});

  /// The category the search was opened from: it is searched first.
  final String? categoryId;

  @override
  State<WordSearchScreen> createState() => _WordSearchScreenState();
}

class _WordSearchScreenState extends State<WordSearchScreen> {
  final _query = TextEditingController();

  late SearchScope _scope = widget.categoryId == null
      ? SearchScope.dictionary
      : SearchScope.category;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final category = AppStoreScope.of(context).catalog
        .categoryById(widget.categoryId ?? '');

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: _QueryField(controller: _query),
            ),
            _ScopeRow(
              category: category,
              selected: _scope,
              onSelected: _searchIn,
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _query,
                builder: (context, _) => _Results(
                  query: _query.text,
                  scope: _scope,
                  category: category,
                  onWiden: () => _searchIn(SearchScope.dictionary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _searchIn(SearchScope scope) => setState(() => _scope = scope);
}

/// Where to look; the category comes first when the search was opened
/// from it.
class _ScopeRow extends StatelessWidget {
  const new({
    required this.category,
    required this.selected,
    required this.onSelected,
  });

  final Category? category;

  final SearchScope selected;

  final ValueChanged<SearchScope> onSelected;

  @override
  Widget build(BuildContext context) {
    return FilterPillRow(
      children: [
        for (final scope in SearchScope.values)
          if (scope != SearchScope.category || category != null)
            FilterPill(
              label: scope.labelFor(category),
              selected: scope == selected,
              onSelected: () => onSelected(scope),
            ),
      ],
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
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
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

/// The hint until something is typed, then the words found in one panel
/// and [_AddOwnWord].
class _Results extends StatelessWidget {
  const new({
    required this.query,
    required this.scope,
    required this.category,
    required this.onWiden,
  });

  final String query;

  final SearchScope scope;

  final Category? category;

  /// Searches the whole dictionary instead of [scope].
  final VoidCallback onWiden;

  @override
  Widget build(BuildContext context) {
    if (query.trim().isEmpty) {
      return const SingleChildScrollView(child: _SearchHint());
    }
    final matches = SearchMatcher.matches(
      scope.wordsOf(AppStoreScope.of(context), category),
      query,
    );
    final canWiden = matches.isEmpty && scope != SearchScope.dictionary;

    return CustomScrollView(
      slivers: [
        _boxed(_Count(count: matches.length), top: 12),
        if (canWiden) _boxed(_WidenButton(onPressed: onWiden)),
        if (matches.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            sliver: SliverPanelList(
              itemCount: matches.length,
              itemBuilder: (_, index) => SearchResultTile(
                match: matches[index],
                showCategory: scope != SearchScope.category,
              ),
            ),
          ),
        _boxed(
          _AddOwnWord(
            query: query,
            categoryId: category?.isOwn ?? false ? category?.id : null,
          ),
          top: 16,
        ),
        SliverSafeArea(top: false, sliver: _boxed(const SizedBox(height: 24))),
      ],
    );
  }

  static Widget _boxed(Widget child, {double top = 0}) => SliverPadding(
    padding: EdgeInsets.fromLTRB(20, top, 20, 0),
    sliver: SliverToBoxAdapter(child: child),
  );
}

class _WidenButton extends StatelessWidget {
  const new({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        onPressed: onPressed,
        child: const Text('Искать во всём словаре'),
      ),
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

/// «Нет нужного слова?» with «Добавить «kaf»». A Cyrillic query may be a
/// translation, so it is not taken as the Serbian text of the new word.
class _AddOwnWord extends StatelessWidget {
  const new({required this.query, required this.categoryId});

  final String query;

  /// The own category the search was opened from.
  final String? categoryId;

  @override
  Widget build(BuildContext context) {
    final serbian = Transliterator.isCyrillic(query) ? '' : query.trim();

    return Column(
      spacing: 8,
      children: [
        const MutedText('Нет нужного слова?', fontSize: 14),
        FilledButton.tonalIcon(
          onPressed: () =>
              openNewWord(context, serbian: serbian, categoryId: categoryId),
          style: AppTheme.tonal(context),
          icon: const Icon(Icons.add),
          label: Text(
            serbian.isEmpty ? 'Добавить своё слово' : 'Добавить «$serbian»',
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
