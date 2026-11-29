import 'package:flutter/widgets.dart';
import 'package:rec_po_rec/app/photo_storage.dart';

/// Makes a [PhotoStorage] available to the word editor and the word menu;
/// tests put one over a temporary folder or a fake. Without a scope the
/// real storage is used.
class PhotoStorageScope extends InheritedWidget {
  const new({required this.storage, required super.child, super.key});

  final PhotoStorage storage;

  static PhotoStorage of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PhotoStorageScope>()?.storage ??
      const PhotoStorage();

  @override
  bool updateShouldNotify(PhotoStorageScope oldWidget) =>
      storage != oldWidget.storage;
}
