import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/rounded_panel.dart';

/// The format of an import file with an example file, which can be saved
/// to fill in (UX audit, D7).
class ImportFormatCard extends StatelessWidget {
  const new({required this.onSaveSample, super.key});

  /// The lines of a file the import reads; the words come from the
  /// documentation.
  static const sample =
      'voda;вода\n'
      'ruka;рука\n'
      'ponos;гордость\n'
      'slovo;буква\n'
      'stolica;стул\n';

  /// The name the example file is saved under.
  static const sampleFileName = 'rec-po-rec-primer.csv';

  /// Saves [sample] as a file; `null` while saving.
  final VoidCallback? onSaveSample;

  @override
  Widget build(BuildContext context) {
    return RoundedPanel(
      color: AppPalette.of(context).surface2,
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          const Text(
            'Файл CSV или TXT в кодировке UTF-8: по строке на слово, поля '
            'через точку с запятой.',
            style: TextStyle(fontSize: 15, height: 1.45),
          ),
          const _Lines('слово;перевод\nслово;перевод;пример;перевод примера'),
          const MutedText('Например:', fontSize: 14),
          const _Lines(sample, framed: true),
          const MutedText(
            'Сербский текст — латиницей или кириллицей. Слова, которые уже '
            'есть в словаре, не добавятся второй раз.',
            fontSize: 14,
          ),
          TextButton.icon(
            onPressed: onSaveSample,
            icon: const Icon(Icons.file_download_outlined),
            label: const Text('Сохранить пример файла'),
          ),
        ],
      ),
    );
  }
}

/// Lines of a file in a monospaced font, on white when [framed].
class _Lines extends StatelessWidget {
  const new(this.text, {this.framed = false});

  final String text;

  final bool framed;

  @override
  Widget build(BuildContext context) {
    final lines = Text(
      text.trimRight(),
      style: Theme.of(context).textTheme.bodyMedium
          ?.copyWith(fontFamily: 'monospace'),
    );
    if (!framed) return lines;

    return SizedBox(
      width: double.infinity,
      child: RoundedPanel(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: lines,
      ),
    );
  }
}
