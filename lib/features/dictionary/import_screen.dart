import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/empty_state.dart';
import 'package:rec_po_rec/domain/import/import_preview.dart';
import 'package:rec_po_rec/domain/import/word_import_parser.dart';
import 'package:rec_po_rec/domain/import/word_import_result.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/features/dictionary/category_chooser.dart';
import 'package:rec_po_rec/features/dictionary/category_icons.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/field_decoration.dart';
import 'package:rec_po_rec/features/dictionary/import_file.dart';
import 'package:rec_po_rec/features/dictionary/import_preview_view.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/rounded_panel.dart';
import 'package:rec_po_rec/features/dictionary/russian_plural.dart';
import 'package:rec_po_rec/features/dictionary/screen_back_button.dart';
import 'package:rec_po_rec/features/dictionary/section_label.dart';

/// Import of own words from a CSV or TXT file (`docs/product/dictionary.md`,
/// «Импорт»): the format, a file, the preview, then a new or an existing
/// category, then «готово».
class ImportScreen extends StatefulWidget {
  const new({this.pickFile = ImportFile.pick, super.key});

  /// Lets the person choose the file; tests pass their own.
  final Future<ImportFile?> Function() pickFile;

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

/// The file read and what it will add.
typedef _Reading = ({
  ImportFile file,
  WordImportResult result,
  ImportPreview preview,
});

/// How many words were added, and where.
typedef _Done = ({int count, String categoryId});

class _ImportScreenState extends State<ImportScreen> {
  final _title = TextEditingController();

  _Reading? _reading;

  var _toNewCategory = true;

  String _categoryId = Category.customWordsId;

  _Done? _done;

  var _busy = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = _done;
    if (done != null) return _DoneView(done: done);
    final reading = _reading;

    return Scaffold(
      appBar: AppBar(
        leading: const ScreenBackButton(),
        titleSpacing: 0,
        title: const Text('Импорт слов'),
      ),
      body: Column(
        children: [
          Expanded(
            child: _ImportBody(state: this, reading: reading),
          ),
          if (reading != null)
            ListenableBuilder(
              listenable: _title,
              builder: (context, _) => _ImportBar(
                count: reading.preview.newCount,
                onPressed: _canImport(reading) ? _import : null,
              ),
            ),
        ],
      ),
    );
  }

  bool _canImport(_Reading reading) =>
      !_busy &&
      reading.preview.newCount > 0 &&
      (!_toNewCategory || _title.text.trim().isNotEmpty);

  void _setToNewCategory(bool toNew) => setState(() => _toNewCategory = toNew);

  void _selectCategory(String id) => setState(() => _categoryId = id);

  Future<void> _pick() async {
    final store = AppStoreScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final file = await widget.pickFile();
      if (file != null && mounted) _read(store, file);
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('Не удалось открыть файл')),
      );
    }
  }

  void _read(AppStore store, ImportFile file) {
    final result = WordImportParser.parseBytes(file.bytes);
    final preview = ImportPreview.of(result.words, store.catalog.words);
    _title.text = file.title;
    setState(() {
      _reading = (file: file, result: result, preview: preview);
    });
  }

  Future<void> _import() async {
    final reading = _reading;
    if (reading == null) return;
    final store = AppStoreScope.read(context);
    setState(() => _busy = true);
    final categoryId = _toNewCategory
        ? await store.createCustomCategory(
            title: _title.text.trim(),
            iconName: CategoryIcons.defaultName,
          )
        : _categoryId;
    final count = await store.importWords(
      reading.preview.newWords,
      categoryId: categoryId,
    );
    if (!mounted) return;
    setState(() => _done = (count: count, categoryId: categoryId));
  }
}

class _ImportBody extends StatelessWidget {
  const new({required this.state, required this.reading});

  final _ImportScreenState state;

  final _Reading? reading;

  @override
  Widget build(BuildContext context) {
    final read = reading;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        const _Format(),
        const SizedBox(height: 16),
        _PickButton(
          again: read != null,
          onPressed: state._busy ? null : state._pick,
        ),
        if (read != null) _ReadingView(state: state, reading: read),
      ],
    );
  }
}

class _Format extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return RoundedPanel(
      color: AppPalette.of(context).surface2,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          const Text(
            'Файл CSV или TXT в кодировке UTF-8: по строке на слово, поля '
            'через точку с запятой.',
            style: TextStyle(fontSize: 15, height: 1.45),
          ),
          Text(
            'слово;перевод\nслово;перевод;пример;перевод примера',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontFamily: 'monospace',
            ),
          ),
          const MutedText(
            'Сербский текст — латиницей или кириллицей. Слова, которые уже '
            'есть в словаре, не добавятся второй раз.',
            fontSize: 14,
          ),
        ],
      ),
    );
  }
}

class _PickButton extends StatelessWidget {
  const new({required this.again, required this.onPressed});

  final bool again;

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final label = Text(again ? 'Выбрать другой файл' : 'Выбрать файл');
    const icon = Icon(Icons.upload_file_outlined);

    return again
        ? OutlinedButton.icon(onPressed: onPressed, icon: icon, label: label)
        : FilledButton.icon(onPressed: onPressed, icon: icon, label: label);
  }
}

/// The preview of the chosen file and where to add its words.
class _ReadingView extends StatelessWidget {
  const new({required this.state, required this.reading});

  final _ImportScreenState state;

  final _Reading reading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          SectionLabel(
            reading.file.name,
            padding: const EdgeInsetsDirectional.only(start: 4),
          ),
          ImportPreviewView(
            preview: reading.preview,
            errors: reading.result.errors,
          ),
          if (reading.preview.newCount > 0) _Destination(state: state),
        ],
      ),
    );
  }
}

/// «В новую категорию» with its title, or «В существующую» with a choice.
class _Destination extends StatelessWidget {
  const new({required this.state});

  final _ImportScreenState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        const SectionLabel(
          'Куда добавить',
          padding: EdgeInsetsDirectional.only(start: 4, top: 8),
        ),
        _DestinationChoice(
          toNew: state._toNewCategory,
          onChanged: state._setToNewCategory,
        ),
        if (state._toNewCategory)
          TextField(
            controller: state._title,
            textCapitalization: TextCapitalization.sentences,
            decoration: FieldDecoration.of(
              context,
              label: 'Название категории',
            ),
          )
        else
          CategoryChooser(
            selectedId: state._categoryId,
            onChanged: state._selectCategory,
          ),
      ],
    );
  }
}

class _DestinationChoice extends StatelessWidget {
  const new({required this.toNew, required this.onChanged});

  final bool toNew;

  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<bool>(
      segments: const [
        ButtonSegment(value: true, label: Text('В новую категорию')),
        ButtonSegment(value: false, label: Text('В существующую')),
      ],
      selected: {toNew},
      showSelectedIcon: false,
      onSelectionChanged: (selected) => onChanged(selected.first),
    );
  }
}

class _ImportBar extends StatelessWidget {
  const new({required this.count, required this.onPressed});

  final int count;

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton(
          onPressed: onPressed,
          child: Text(
            count == 0
                ? 'Новых слов нет'
                : 'Добавить ${RussianPlural.words(count)}',
          ),
        ),
      ),
    );
  }
}

class _DoneView extends StatelessWidget {
  const new({required this.done});

  final _Done done;

  @override
  Widget build(BuildContext context) {
    final title = AppStoreScope.of(context).catalog
        .categoryById(done.categoryId)
        ?.title;

    return Scaffold(
      appBar: AppBar(leading: const ScreenBackButton.close()),
      body: EmptyState(
        icon: Icons.check_circle_outline,
        title: 'Готово',
        message:
            'Добавлено ${RussianPlural.words(done.count)} в категорию '
            '«$title».',
        actionLabel: 'Открыть категорию',
        onAction: () => replaceWithCategoryWords(context, done.categoryId),
        secondaryActionLabel: 'Закрыть',
        onSecondaryAction: () => Navigator.of(context).pop(),
      ),
    );
  }
}
