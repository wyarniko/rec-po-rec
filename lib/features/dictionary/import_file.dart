import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;

/// A file chosen for import: its name and bytes.
@immutable
class ImportFile {
  const new({required this.name, required this.bytes});

  final String name;

  final List<int> bytes;

  /// The name without its extension: the default title of a new category.
  String get title => path.basenameWithoutExtension(name);

  /// Lets the person choose a CSV or TXT file; `null` when they cancelled.
  static Future<ImportFile?> pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['csv', 'txt'],
    );
    if (file == null) return null;

    return ImportFile(name: file.name, bytes: await file.readAsBytes());
  }
}
