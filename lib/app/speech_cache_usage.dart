import 'package:flutter/foundation.dart';

/// Space taken by the synthesized speech kept on the device.
@immutable
class SpeechCacheUsage {
  const new({required this.bytes, required this.entries});

  static const empty = SpeechCacheUsage(bytes: 0, entries: 0);

  /// Size of the sound files.
  final int bytes;

  /// Number of the sound files.
  final int entries;

  bool get isEmpty => entries == 0;

  @override
  bool operator ==(Object other) =>
      other is SpeechCacheUsage &&
      other.bytes == bytes &&
      other.entries == entries;

  @override
  int get hashCode => Object.hash(bytes, entries);

  @override
  String toString() => 'SpeechCacheUsage($bytes bytes, $entries entries)';
}
