import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:rec_po_rec/core/time/clock.dart';

/// The person's own photos of words (`docs/product/dictionary.md`, «Свои
/// слова и правки»): chosen from the gallery and copied into the app's
/// support directory, under [folderName].
///
/// An own photo is stored by its absolute path: in `Word.imageAsset` of an
/// own word, in `WordEdit.imagePath` of a built-in one. Shipped photos are
/// asset paths, which are relative; this class never touches them.
class PhotoStorage {
  const new({
    this.directory = getApplicationSupportDirectory,
    this.clock = const SystemClock(),
  });

  /// Folder of the photos inside [directory].
  static const folderName = 'photos';

  /// The directory the photo folder lives in; tests pass a temporary one.
  final Future<Directory> Function() directory;

  /// Stamps the file names, so a replaced photo never shares a name with
  /// the old one.
  final Clock clock;

  /// Whether [path] is a photo of the person rather than a shipped asset.
  static bool isOwn(String? path) => path != null && p.isAbsolute(path);

  /// Lets the person choose a photo from the gallery and copies it for the
  /// word [wordId]; returns the path of the copy, `null` when they
  /// cancelled.
  Future<String?> pick(String wordId) async {
    final file = await FilePicker.pickFile(type: FileType.image);
    if (file == null) return null;

    return await save(wordId, name: file.name, bytes: file.readAsByteStream());
  }

  /// Writes [bytes] of the photo [name] for the word [wordId] to
  /// `photos/<id>-<timestamp>.<ext>`; returns the path of the file.
  Future<String> save(
    String wordId, {
    required String name,
    required Stream<List<int>> bytes,
  }) async {
    final folder = await _folder();
    await folder.create(recursive: true);
    final file = File(p.join(folder.path, _fileName(wordId, name)));
    await bytes.pipe(file.openWrite());

    return file.path;
  }

  /// Deletes the own photo at [path]. Assets, files outside the photo
  /// folder and missing files are left alone.
  Future<void> delete(String? path) async {
    if (path == null || !isOwn(path)) return;
    final folder = await _folder();
    if (!p.isWithin(folder.path, path)) return;
    try {
      await File(path).delete();
    } on FileSystemException {
      // Already gone: nothing to delete.
    }
  }

  Future<Directory> _folder() async =>
      Directory(p.join((await directory()).path, folderName));

  /// `<id>-<timestamp>.<ext>`; characters other than letters, digits, `-`
  /// and `_` in the id become `_`.
  String _fileName(String wordId, String name) {
    final id = wordId.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_');
    final stamp = clock.now().microsecondsSinceEpoch;

    return '$id-$stamp${p.extension(name).toLowerCase()}';
  }
}
