import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/app/photo_storage_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/category.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/category_chooser.dart';
import 'package:rec_po_rec/features/dictionary/example_controllers.dart';
import 'package:rec_po_rec/features/dictionary/example_fields.dart';
import 'package:rec_po_rec/features/dictionary/field_decoration.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/photo_draft.dart';
import 'package:rec_po_rec/features/dictionary/screen_back_button.dart';
import 'package:rec_po_rec/features/dictionary/serbian_label.dart';
import 'package:rec_po_rec/features/dictionary/serbian_word_field.dart';
import 'package:rec_po_rec/features/dictionary/word_draft.dart';
import 'package:rec_po_rec/features/dictionary/word_photo_field.dart';

/// «Своё слово» and «Править слово» (`docs/product/dictionary.md`, «Свои
/// слова и правки»).
///
/// An own word takes the Serbian text (Cyrillic is shown under the field),
/// the translation, up to three examples, a photo from the gallery and a
/// category, «Свои слова» by default; the editor warns when the word is
/// already in the dictionary. A built-in word keeps its Serbian text: the
/// translation, the examples and the photo change, and the change is stored
/// as an edit.
class WordEditorScreen extends StatefulWidget {
  const new({this.word, this.initialSerbian = '', this.categoryId, super.key});

  /// The word to edit; `null` adds an own word.
  final Word? word;

  /// Serbian text of a new word, for example the search query.
  final String initialSerbian;

  /// Category of a new word; «Свои слова» when `null`.
  final String? categoryId;

  @override
  State<WordEditorScreen> createState() => _WordEditorScreenState();
}

class _WordEditorScreenState extends State<WordEditorScreen> {
  final _form = GlobalKey<FormState>();

  final _serbian = TextEditingController();

  final _translation = TextEditingController();

  final _examples = <ExampleControllers>[];

  String _categoryId = Category.customWordsId;

  PhotoDraft? _photoDraft;

  /// Id of the word; a new word gets one with its first photo or on save.
  String? _wordId;

  var _saving = false;

  /// The gallery is open.
  var _picking = false;

  /// A save failed: fields check themselves as they change.
  var _checking = false;

  @override
  void initState() {
    super.initState();
    _photoDraft = PhotoDraft(
      storage: PhotoStorageScope.of(context),
      initial: widget.word?.imageAsset,
    );
    final word = widget.word;
    if (word == null) {
      _serbian.text = widget.initialSerbian;
      _examples.add(ExampleControllers());
      _categoryId = widget.categoryId ?? Category.customWordsId;
    } else {
      _fill(word);
    }
  }

  @override
  void dispose() {
    unawaited(_photoDraft?.discard());
    _serbian.dispose();
    _translation.dispose();
    for (final pair in _examples) {
      pair.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.word;

    return Scaffold(
      appBar: AppBar(
        leading: const ScreenBackButton.close(
          tooltip: 'Закрыть без сохранения',
        ),
        titleSpacing: 0,
        title: Text(word == null ? 'Своё слово' : 'Править слово'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Form(
              key: _form,
              autovalidateMode: _checking
                  ? AutovalidateMode.always
                  : AutovalidateMode.disabled,
              child: _Fields(state: this),
            ),
          ),
          _SaveBar(onSave: _saving ? null : _save),
        ],
      ),
    );
  }

  bool get _isBuiltIn => widget.word?.isCustom == false;

  PhotoDraft get _photo => _photoDraft!;

  /// Puts the text of [word] in the fields.
  void _fill(Word word) {
    _serbian.text = word.serbian;
    _translation.text = word.translation;
    _examples.addAll(word.examples.map(ExampleControllers.of));
    if (_examples.isEmpty) _examples.add(ExampleControllers());
    _categoryId = word.categoryIds.firstOrNull ?? Category.customWordsId;
  }

  WordDraft get _draft => WordDraft(
    serbian: _serbian.text,
    translation: _translation.text,
    examples: [for (final pair in _examples) pair.example],
    imagePath: _photo.path,
  );

  String _idOf(AppStore store) =>
      _wordId ??= widget.word?.id ?? store.newCustomId('custom');

  void _addExample() => setState(() => _examples.add(ExampleControllers()));

  void _removeExample(ExampleControllers pair) {
    setState(() => _examples.remove(pair));
    pair.dispose();
  }

  void _selectCategory(String id) => setState(() => _categoryId = id);

  void _pickPhoto() => unawaited(_choosePhoto());

  void _removePhoto() => unawaited(_takePhotoAway());

  /// «Выбрать из галереи»; the photo is copied at once.
  Future<void> _choosePhoto() async {
    final id = _idOf(AppStoreScope.read(context));
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _picking = true);
    try {
      await _photo.pick(id);
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('Не удалось открыть картинку')),
      );
    }
    if (mounted) {
      setState(() => _picking = false);
    } else {
      // Closed while the gallery was open: the copy is not needed.
      unawaited(_photo.discard());
    }
  }

  /// «Убрать»: a built-in word gets its shipped photo back.
  Future<void> _takePhotoAway() async {
    final word = widget.word;
    final shipped = word != null && _isBuiltIn
        ? await _shippedPhoto(word.id)
        : null;
    if (!mounted) return;
    setState(() => _photo.remove(fallback: shipped));
  }

  /// The photo of the built-in word [wordId] in the dictionary.
  Future<String?> _shippedPhoto(String wordId) async {
    final words = await AppStoreScope.read(context).services.dictionary.words();

    return words.where((word) => word.id == wordId).firstOrNull?.imageAsset;
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) {
      setState(() => _checking = true);

      return;
    }
    final store = AppStoreScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    final message = await _store(store, _draft);
    unawaited(_photo.commit());
    navigator.pop();
    if (message != null) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  /// Saves [draft]; returns what to tell the person, `null` when nothing
  /// changed.
  Future<String?> _store(AppStore store, WordDraft draft) {
    final word = widget.word;

    return word != null && !word.isCustom
        ? _storeEdit(store, draft, word)
        : _storeOwn(store, draft, word);
  }

  /// The edit of the built-in [word]; nothing when the text is the same.
  Future<String?> _storeEdit(AppStore store, WordDraft draft, Word word) async {
    if (draft.sameAs(word)) return null;
    await store.saveEdit(draft.toEdit(word.id));

    return 'Изменения сохранены';
  }

  /// A new own word, or the own [word] changed.
  Future<String?> _storeOwn(AppStore store, WordDraft draft, Word? word) async {
    await store.saveCustomWord(
      draft.toCustomWord(
        id: _idOf(store),
        categoryIds: _categoryIds(word),
        previous: word,
      ),
    );
    if (word != null) return 'Изменения сохранены';
    final title = store.catalog.categoryById(_categoryId)?.title;

    return 'Слово добавлено в «$title»';
  }

  /// The chosen category first, then the other categories of [word].
  List<String> _categoryIds(Word? word) =>
      {_categoryId, ...?word?.categoryIds.skip(1)}.toList();
}

class _Fields extends StatelessWidget {
  const new({required this.state});

  final _WordEditorScreenState state;

  @override
  Widget build(BuildContext context) {
    final fromQuery = state.widget.initialSerbian.isNotEmpty;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          _SerbianPart(state: state),
          _TranslationField(
            controller: state._translation,
            autofocus: state.widget.word == null && fromQuery,
          ),
          _ExampleList(state: state),
          _PhotoPart(state: state),
          if (!state._isBuiltIn)
            CategoryChooser(
              selectedId: state._categoryId,
              onChanged: state._selectCategory,
            ),
        ],
      ),
    );
  }
}

/// «Картинка»: only the person's own photo can be taken away.
class _PhotoPart extends StatelessWidget {
  const new({required this.state});

  final _WordEditorScreenState state;

  @override
  Widget build(BuildContext context) {
    final photo = state._photo;

    return WordPhotoField(
      path: photo.path,
      onPick: state._picking ? null : state._pickPhoto,
      onRemove: photo.isOwn ? state._removePhoto : null,
    );
  }
}

/// The Serbian field of an own word, or the fixed text of a built-in one.
class _SerbianPart extends StatelessWidget {
  const new({required this.state});

  final _WordEditorScreenState state;

  @override
  Widget build(BuildContext context) {
    final word = state.widget.word;
    if (word != null && state._isBuiltIn) return _BuiltInSerbian(word: word);

    return SerbianWordField(
      controller: state._serbian,
      exceptWordId: word?.id,
      autofocus: word == null && state.widget.initialSerbian.isEmpty,
    );
  }
}

class _TranslationField extends StatelessWidget {
  const new({required this.controller, required this.autofocus});

  final TextEditingController controller;

  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      textInputAction: TextInputAction.next,
      decoration: FieldDecoration.of(
        context,
        label: 'Перевод',
        hint: 'По-русски, одно-три слова',
      ),
      validator: WordDraft.translationError,
    );
  }
}

/// The example fields and «Добавить пример».
class _ExampleList extends StatelessWidget {
  const new({required this.state});

  final _WordEditorScreenState state;

  @override
  Widget build(BuildContext context) {
    final examples = state._examples;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        for (final pair in examples)
          ExampleFields(
            key: ObjectKey(pair),
            controllers: pair,
            onRemove: examples.length > 1
                ? () => state._removeExample(pair)
                : null,
          ),
        if (examples.length < ExampleFields.maxCount)
          _AddExampleButton(onPressed: state._addExample),
      ],
    );
  }
}

/// The Serbian text of a built-in word, which cannot be changed.
class _BuiltInSerbian extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        SerbianLabel(word.serbian, fontSize: 28),
        const MutedText(
          'Сербский текст встроенного слова не меняется; правятся перевод, '
          'примеры и картинка.',
        ),
      ],
    );
  }
}

class _AddExampleButton extends StatelessWidget {
  const new({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.add),
        label: const Text('Добавить пример'),
      ),
    );
  }
}

class _SaveBar extends StatelessWidget {
  const new({required this.onSave});

  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: AppPalette.of(context).surface2)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: onSave,
              child: const Text('Сохранить'),
            ),
          ),
        ),
      ),
    );
  }
}
