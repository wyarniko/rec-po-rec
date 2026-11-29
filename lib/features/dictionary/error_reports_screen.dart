import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/widgets/empty_state.dart';
import 'package:rec_po_rec/domain/model/user_content.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_store.dart';
import 'package:rec_po_rec/features/dictionary/error_reports_export.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/rounded_panel.dart';
import 'package:rec_po_rec/features/dictionary/screen_back_button.dart';
import 'package:rec_po_rec/features/dictionary/serbian_label.dart';

/// Words marked with «пометить ошибку», with comments and dates, newest
/// first. A mark can be removed; «Выгрузить» saves the list as a file.
class ErrorReportsScreen extends StatelessWidget {
  const new({this.saveFile = ErrorReportsExport.save, super.key});

  /// Saves the exported file; tests pass their own.
  final TextFileSaver saveFile;

  @override
  Widget build(BuildContext context) {
    final reports = AppStoreScope.of(context).errorReports.reversed.toList();

    return Scaffold(
      appBar: AppBar(
        leading: const ScreenBackButton(),
        titleSpacing: 0,
        title: const Text('Помеченные ошибки'),
      ),
      body: reports.isEmpty ? const _NoReports() : _ReportList(reports),
      bottomNavigationBar: reports.isEmpty
          ? null
          : _ExportBar(onExport: () => _export(context)),
    );
  }

  Future<void> _export(BuildContext context) async {
    final store = AppStoreScope.read(context);
    final messenger = ScaffoldMessenger.of(context);
    final name = ErrorReportsExport.fileName(store.now());
    final content = ErrorReportsExport.content(
      store.errorReports,
      store.wordOrHidden,
    );
    try {
      final saved = await saveFile(name, content);
      if (saved) {
        messenger.showSnackBar(const SnackBar(content: Text('Файл сохранён')));
      }
    } on Exception {
      messenger.showSnackBar(
        const SnackBar(content: Text('Не удалось сохранить файл')),
      );
    }
  }
}

class _ExportBar extends StatelessWidget {
  const new({required this.onExport});

  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: FilledButton.icon(
          onPressed: onExport,
          icon: const Icon(Icons.file_download_outlined),
          label: const Text('Выгрузить файлом'),
        ),
      ),
    );
  }
}

class _NoReports extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      title: 'Ошибок не помечено',
      message:
          'Если в слове что-то не так, выберите «Пометить ошибку» в меню «⋮» '
          'на карточке слова.',
      icon: Icons.flag_outlined,
    );
  }
}

class _ReportList extends StatelessWidget {
  const new(this.reports);

  final List<ErrorReport> reports;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: reports.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => _ReportTile(report: reports[index]),
    );
  }
}

class _ReportTile extends StatelessWidget {
  const new({required this.report});

  final ErrorReport report;

  @override
  Widget build(BuildContext context) {
    return RoundedPanel(
      onTap: () => openWordDetails(context, report.wordId),
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 4, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _ReportText(report: report)),
          IconButton(
            onPressed: () =>
                AppStoreScope.read(context).deleteErrorReport(report.wordId),
            icon: const Icon(Icons.delete_outline),
            tooltip: 'Снять пометку',
          ),
        ],
      ),
    );
  }
}

/// The word, its translation, the comment and the date of a mark.
class _ReportText extends StatelessWidget {
  const new({required this.report});

  final ErrorReport report;

  @override
  Widget build(BuildContext context) {
    final word = AppStoreScope.of(context).wordOrHidden(report.wordId);
    final comment = report.comment;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        SerbianLabel(word?.serbian ?? report.wordId),
        if (word != null) Text(word.translation),
        if (comment == null)
          const MutedText('Без комментария', fontSize: 14)
        else
          Text(comment),
        MutedText(_shownDate(report.at)),
      ],
    );
  }
}

/// «27.11.2026, 09:05».
String _shownDate(DateTime at) {
  String two(int value) => value.toString().padLeft(2, '0');

  return '${two(at.day)}.${two(at.month)}.${at.year}, '
      '${two(at.hour)}:${two(at.minute)}';
}
