import 'package:rec_po_rec/app/photo_storage.dart';

/// The photo of a word while its editor is open (`docs/product/
/// dictionary.md`, «Свои слова и правки»).
///
/// A photo chosen from the gallery is copied at once, so the preview and
/// the saved word use the same file. Copies that end up unused are deleted
/// when the editor saves ([commit]) or closes without saving ([discard]);
/// the person's old photo is deleted once a save replaces it.
class PhotoDraft {
  new({required this.storage, required String? initial})
    : _initial = initial,
      _path = initial;

  final PhotoStorage storage;

  /// The photo of the word when the editor opened.
  final String? _initial;

  String? _path;

  /// Photos copied while the editor is open.
  final _copies = <String>{};

  /// The photo shown: the person's own photo, a shipped asset or `null`.
  String? get path => _path;

  /// Whether the photo shown is the person's own, so it can be taken away.
  bool get isOwn => PhotoStorage.isOwn(_path);

  /// Lets the person choose a photo from the gallery for the word
  /// [wordId]; `false` when they cancelled.
  Future<bool> pick(String wordId) async {
    final copy = await storage.pick(wordId);
    if (copy == null) return false;
    _copies.add(copy);
    _path = copy;

    return true;
  }

  /// «Убрать»: shows [fallback] instead of the person's own photo, the
  /// shipped photo of a built-in word or `null`. A shipped photo stays.
  void remove({String? fallback}) {
    if (isOwn) _path = fallback;
  }

  /// The word was saved with [path]: deletes the photos it no longer uses.
  Future<void> commit() {
    final unused = {if (PhotoStorage.isOwn(_initial)) ?_initial, ..._copies}
      ..remove(_path);
    _copies.clear();

    return _deleteAll(unused);
  }

  /// The editor closed without saving: deletes the photos copied for it.
  Future<void> discard() {
    final copies = {..._copies};
    _copies.clear();

    return _deleteAll(copies);
  }

  Future<void> _deleteAll(Set<String> paths) async {
    for (final path in paths) {
      await storage.delete(path);
    }
  }
}
