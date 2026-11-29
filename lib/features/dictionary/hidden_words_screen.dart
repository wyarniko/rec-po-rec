import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/core/widgets/empty_state.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/rounded_panel.dart';
import 'package:rec_po_rec/features/dictionary/screen_back_button.dart';
import 'package:rec_po_rec/features/dictionary/serbian_label.dart';

/// Built-in words the person deleted: deleting hides a built-in word, and
/// here it comes back.
class HiddenWordsScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final words = AppStoreScope.of(context).catalog.hiddenWords;

    return Scaffold(
      appBar: AppBar(
        leading: const ScreenBackButton(),
        titleSpacing: 0,
        title: const Text('Скрытые слова'),
      ),
      body: words.isEmpty
          ? const EmptyState(
              title: 'Скрытых слов нет',
              icon: Icons.visibility_outlined,
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              itemCount: words.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _HiddenTile(word: words[index]),
            ),
    );
  }
}

class _HiddenTile extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    return RoundedPanel(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [SerbianLabel(word.serbian), Text(word.translation)],
            ),
          ),
          TextButton(
            onPressed: () => AppStoreScope.read(context).restoreWord(word.id),
            child: const Text('Вернуть'),
          ),
        ],
      ),
    );
  }
}
