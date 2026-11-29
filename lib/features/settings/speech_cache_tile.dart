import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/features/shell/russian_plural.dart';

/// «Кэш озвучки: 12 МБ, 240 записей» with «Очистить»: the synthesized
/// speech kept on the device. Counted again whenever speech changes.
class SpeechCacheTile extends StatefulWidget {
  const new({required this.speech, super.key});

  final SpeechService speech;

  /// The row's title for [usage].
  static String describe(SpeechCacheUsage usage) => usage.isEmpty
      ? 'Кэш озвучки пуст'
      : 'Кэш озвучки: ${_size(usage.bytes)}, '
            '${countText(usage.entries, 'запись', 'записи', 'записей')}';

  /// `40 КБ`, `1,5 МБ`, `12 МБ`.
  static String _size(int bytes) {
    const kilobyte = 1024;
    const megabyte = kilobyte * kilobyte;
    if (bytes < megabyte) return '${(bytes / kilobyte).ceil()} КБ';
    final megabytes = bytes / megabyte;
    final shown = megabytes < 10
        ? megabytes.toStringAsFixed(1).replaceAll('.', ',')
        : '${megabytes.round()}';

    return '$shown МБ';
  }

  @override
  State<SpeechCacheTile> createState() => _SpeechCacheTileState();
}

class _SpeechCacheTileState extends State<SpeechCacheTile> {
  Future<SpeechCacheUsage>? _usage;

  @override
  void initState() {
    super.initState();
    _usage = widget.speech.cacheUsage();
    widget.speech.status.addListener(_count);
  }

  @override
  void didUpdateWidget(SpeechCacheTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.speech == widget.speech) return;
    oldWidget.speech.status.removeListener(_count);
    widget.speech.status.addListener(_count);
    _usage = widget.speech.cacheUsage();
  }

  @override
  void dispose() {
    widget.speech.status.removeListener(_count);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SpeechCacheUsage>(
      future: _usage,
      builder: (context, snapshot) => _CacheRow(
        usage: snapshot.data ?? SpeechCacheUsage.empty,
        onClear: () => unawaited(_clear()),
      ),
    );
  }

  void _count() {
    if (!mounted) return;
    final usage = widget.speech.cacheUsage();
    setState(() {
      _usage = usage;
    });
  }

  Future<void> _clear() async {
    await widget.speech.clearCache();
    _count();
  }
}

class _CacheRow extends StatelessWidget {
  const new({required this.usage, required this.onClear});

  final SpeechCacheUsage usage;

  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 64,
      title: Text(SpeechCacheTile.describe(usage)),
      subtitle: const Text('Озвученное звучит сразу, без движка'),
      trailing: TextButton(
        onPressed: usage.isEmpty ? null : onClear,
        child: const Text('Очистить'),
      ),
    );
  }
}
