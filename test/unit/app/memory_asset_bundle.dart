import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// An [AssetBundle] of the given files in memory; a missing one fails to
/// load, as on the device.
class MemoryAssetBundle extends CachingAssetBundle {
  new(this.files);

  /// Contents by asset key.
  final Map<String, List<int>> files;

  /// Keys asked for with [load], in order.
  final loaded = <String>[];

  @override
  Future<ByteData> load(String key) async {
    loaded.add(key);
    final bytes = files[key];
    if (bytes == null) throw FlutterError('Unable to load asset: "$key".');

    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}

/// A recording that the fake platform plays as [text]: the text, then
/// silence.
List<int> recordingOf(String text) => [
  ...utf8.encode(text),
  ...List.filled(2000, 0),
];
