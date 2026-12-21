import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/widgets/card_surface.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';
import 'package:rec_po_rec/domain/catalog/word_catalog.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/word.dart';

/// An open card with a word of the dictionary: it changes at once with the
/// script, the stress and the picture.
class CardPreview extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final word = _sample(store.catalog);
    if (word == null) return const SizedBox.shrink();
    final settings = store.settings;

    return Semantics(
      container: true,
      label: 'Пример карточки',
      child: CardSurface(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 12,
          children: [
            if (settings.imageTiming != ImageTiming.never)
              WordImage(path: word.imageAsset, height: 120),
            SerbianWordText(
              word.serbian,
              script: settings.script,
              stressIndex: word.stressIndex,
              showStress: settings.showStress,
              size: SerbianTextSize.title,
            ),
            Text(
              word.translation,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }

  /// The most frequent word with a picture and a known stress; any word of
  /// a dictionary without such ones.
  static Word? _sample(WordCatalog catalog) =>
      catalog.words
          .where((word) => word.imageAsset != null && word.stressIndex != null)
          .firstOrNull ??
      catalog.words.firstOrNull;
}
