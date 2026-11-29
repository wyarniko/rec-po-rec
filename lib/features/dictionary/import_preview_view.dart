import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/import/import_preview.dart';
import 'package:rec_po_rec/domain/import/word_import_error.dart';
import 'package:rec_po_rec/features/dictionary/import_first_lines.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/rounded_panel.dart';
import 'package:rec_po_rec/features/dictionary/section_label.dart';

/// What an import file will add: how many words are new, how many are
/// already in the dictionary, the first lines as read, and the lines that
/// could not be read.
class ImportPreviewView extends StatelessWidget {
  const new({required this.preview, required this.errors, super.key});

  /// Lines with errors shown before «и ещё N».
  static const maxShown = 20;

  final ImportPreview preview;

  final List<WordImportError> errors;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: _Count(label: 'Новых слов', count: preview.newCount),
            ),
            Expanded(
              child: _Count(
                label: 'Уже есть в словаре',
                count: preview.existingCount,
              ),
            ),
          ],
        ),
        ImportFirstLines(preview: preview),
        if (errors.isNotEmpty) _Errors(errors: errors),
      ],
    );
  }
}

class _Errors extends StatelessWidget {
  const new({required this.errors});

  final List<WordImportError> errors;

  @override
  Widget build(BuildContext context) {
    const shown = ImportPreviewView.maxShown;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        SectionLabel(
          'Не прочитаны строки · ${errors.length}',
          padding: const EdgeInsetsDirectional.only(start: 4, top: 8),
        ),
        for (final error in errors.take(shown)) _ErrorLine(error: error),
        if (errors.length > shown) Text('и ещё ${errors.length - shown}'),
      ],
    );
  }
}

class _Count extends StatelessWidget {
  const new({required this.label, required this.count});

  final String label;

  final int count;

  @override
  Widget build(BuildContext context) {
    return RoundedPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text('$count', style: Theme.of(context).textTheme.headlineSmall),
          MutedText(label),
        ],
      ),
    );
  }
}

class _ErrorLine extends StatelessWidget {
  const new({required this.error});

  static const Map<WordImportErrorReason, String> reasons = {
    WordImportErrorReason.fieldCount: 'нужно два или четыре поля через «;»',
    WordImportErrorReason.incompleteExample: 'нужны и пример, и его перевод',
    WordImportErrorReason.missingSerbian: 'нет сербского слова',
    WordImportErrorReason.missingTranslation: 'нет перевода',
    WordImportErrorReason.nonSerbianLetters: 'буквы не из сербского алфавита',
    WordImportErrorReason.invalidEncoding: 'текст не в кодировке UTF-8',
  };

  final WordImportError error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = error.text;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Text(
            'Строка ${error.line}: ${reasons[error.reason]}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
          Text(
            text.substring(0, math.min(text.length, 80)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: AppTheme.serbianFontFamily,
              fontSize: 14,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
