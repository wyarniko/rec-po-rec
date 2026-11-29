import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/dictionary/category_actions.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';

/// «Добавить в словарь»: a bottom sheet with an own word, an import from a
/// file with its format in short, and a new category (UX audit, D1).
class AddSheet extends StatelessWidget {
  const new({super.key});

  /// Shows the sheet and opens what the person chose.
  static Future<void> show(BuildContext context) async {
    final choice = await showModalBottomSheet<_AddChoice>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddSheet(),
    );
    if (choice != null && context.mounted) await choice.open(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Text(
              'Добавить в словарь',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const _Choices(),
            const _ImportNote(),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Отмена'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A row of [AddSheet].
enum _AddChoice {
  ownWord(
    'Своё слово',
    'Сербское слово и перевод — вручную',
    Icons.add,
    openNewWord,
  ),
  importFile(
    'Импорт из файла',
    'CSV или TXT: «слово;перевод», по строке на слово',
    Icons.upload_file_outlined,
    openImport,
  ),
  newCategory(
    'Новая категория',
    'Название и значок',
    Icons.create_new_folder_outlined,
    CategoryActions.create,
  );

  new(this.title, this.subtitle, this.icon, this.open);

  final String title;

  final String subtitle;

  final IconData icon;

  /// Opens what the row stands for.
  final Future<void> Function(BuildContext context) open;
}

/// The three choices in a card with hairlines between them.
class _Choices extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        side: BorderSide(color: palette.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final (index, choice) in _AddChoice.values.indexed) ...[
            if (index > 0)
              Divider(height: 1, indent: 16, color: palette.surface2),
            _ChoiceRow(choice: choice),
          ],
        ],
      ),
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const new({required this.choice});

  final _AddChoice choice;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.of(context).pop(choice),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            spacing: 14,
            children: [
              _ChoiceIcon(choice.icon),
              Expanded(child: _ChoiceText(choice: choice)),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChoiceIcon extends StatelessWidget {
  const new(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 40,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppPalette.of(context).surface2,
          borderRadius: const BorderRadius.all(Radius.circular(12)),
        ),
        child: Icon(
          icon,
          color: Theme.of(context).colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}

class _ChoiceText extends StatelessWidget {
  const new({required this.choice});

  final _AddChoice choice;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(
          choice.title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        MutedText(choice.subtitle, fontSize: 14),
      ],
    );
  }
}

/// What the import does with words that are already there.
class _ImportNote extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Icon(
          Icons.info_outline,
          size: 20,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const Expanded(
          child: MutedText(
            'Перед импортом покажем, сколько слов новых. Слова, которые уже '
            'есть, второй раз не добавятся.',
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
