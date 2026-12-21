import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/word_row.dart';

/// A word of a word list: Serbian in the chosen script and the translation.
class WordListTile extends StatelessWidget {
  const new({
    required this.word,
    required this.onTap,
    this.onLongPress,
    this.picked,
    super.key,
  });

  final Word word;

  final VoidCallback onTap;

  final VoidCallback? onLongPress;

  /// Whether the word is picked; `null` when words are not being picked.
  final bool? picked;

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.of(context).settings;

    return WordRow(
      word: word,
      onTap: onTap,
      onLongPress: onLongPress,
      picked: picked,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          SerbianWordText(
            word.serbian,
            script: settings.script,
            stressIndex: word.stressIndex,
            showStress: settings.showStress,
            size: SerbianTextSize.body,
            textAlign: TextAlign.start,
            inline: true,
          ),
          Text(word.translation, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}
