import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/examples_list.dart';
import 'package:rec_po_rec/core/widgets/grammar_line.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
import 'package:rec_po_rec/core/widgets/speak_button.dart';
import 'package:rec_po_rec/core/widgets/word_badges.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/session/auto_speak.dart';
import 'package:rec_po_rec/features/session/card_label.dart';
import 'package:rec_po_rec/features/session/card_menu_button.dart';
import 'package:rec_po_rec/features/session/card_photo_size.dart';
import 'package:rec_po_rec/features/session/card_scroll_body.dart';
import 'package:rec_po_rec/features/session/card_word_text.dart';
import 'package:rec_po_rec/features/session/image_timing_rules.dart';
import 'package:rec_po_rec/features/session/script_text.dart';
import 'package:rec_po_rec/features/session/session_voice.dart';
import 'package:rec_po_rec/features/session/short_grammar.dart';

/// The card on selection (`docs/product/learning.md`, «Отбор»): the word in
/// the language chosen in settings with its grammar line and speech; a tap
/// opens the translation, the photo and the examples.
class SelectionCard extends StatelessWidget {
  const new({
    required this.card,
    required this.revealed,
    required this.onReveal,
    super.key,
  });

  final SessionCard card;

  final bool revealed;

  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    if (revealed) return _OpenSelection(card: card);

    return GestureDetector(
      onTap: onReveal,
      behavior: HitTestBehavior.opaque,
      child: _ClosedSelection(card: card, onReveal: onReveal),
    );
  }
}

class _ClosedSelection extends StatelessWidget {
  const new({required this.card, required this.onReveal});

  final SessionCard card;

  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.read(context).settings;
    final word = card.word;
    final serbian = card.direction == Direction.recognition;

    return CardScrollBody(
      children: [
        _Header(word: word),
        if (word.imageAsset != null &&
            showsImageFirst(settings.imageTiming, serbianShown: serbian))
          WordImage(path: word.imageAsset, height: CardPhotoSize.face),
        if (serbian)
          AutoSpeak(
            latin: word.serbian,
            child: _SerbianFace(word: word, withSpeech: true),
          )
        else
          _TranslationFace(word: word),
        _RevealPanel(serbianShown: serbian, onTap: onReveal),
      ],
    );
  }
}

class _OpenSelection extends StatelessWidget {
  const new({required this.card});

  final SessionCard card;

  @override
  Widget build(BuildContext context) {
    final settings = AppStoreScope.read(context).settings;
    final word = card.word;

    return CardScrollBody(
      alignment: MainAxisAlignment.start,
      children: [
        _Header(word: word),
        AutoSpeak(
          latin: word.serbian,
          enabled: card.direction == Direction.production,
          child: _SerbianFace(word: word, withSpeech: true),
        ),
        const Divider(),
        CardWordText(word.translation, fontSize: 28),
        if (word.isFalseFriend)
          _FalseFriendNote(word: word, settings: settings),
        if (word.imageAsset != null && showsImageOpen(settings.imageTiming))
          WordImage(path: word.imageAsset, height: CardPhotoSize.open),
        if (word.examples.isNotEmpty)
          ExamplesList(
            examples: word.examples,
            word: word.serbian,
            script: settings.script,
            onSpeak: SessionVoice.of(context).exampleAction,
          ),
      ],
    );
  }
}

/// Category or the marks of the word, and the card menu.
class _Header extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final marked = word.isFalseFriend || word.isTranslationUnverified;

    return Row(
      spacing: 8,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: marked
                ? WordBadges(
                    falseFriend: word.isFalseFriend,
                    translationUnverified: word.isTranslationUnverified,
                  )
                : _CategoryLabel(word: word),
          ),
        ),
        CardMenuButton(word: word),
      ],
    );
  }
}

class _CategoryLabel extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.read(context);
    final selected = store.settings.selectedCategoryIds;
    final id =
        word.categoryIds.where(selected.contains).firstOrNull ??
        word.categoryIds.firstOrNull;
    final title = id == null ? null : store.catalog.categoryById(id)?.title;

    return title == null ? const SizedBox.shrink() : CardLabel(title);
  }
}

/// The Serbian word in the chosen script, its grammar line and speech.
class _SerbianFace extends StatelessWidget {
  const new({required this.word, required this.withSpeech});

  final Word word;

  final bool withSpeech;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.read(context);
    final settings = store.settings;

    return Column(
      spacing: 8,
      children: [
        SerbianWordText(
          word.serbian,
          script: settings.script,
          stressIndex: word.stressIndex,
          showStress: settings.showStress,
        ),
        GrammarLine(
          word: word,
          aspectPair: store.catalog.aspectPair(word.id),
          onAspectPairTap: (id) => openWordDetails(context, id),
          script: settings.script,
        ),
        if (withSpeech)
          SpeakButton(onPressed: SessionVoice.of(context).action(word.serbian)),
      ],
    );
  }
}

/// The translation shown first when selection is in Russian.
class _TranslationFace extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final grammar = shortGrammar(word);

    return Column(
      spacing: 8,
      children: [
        CardWordText(word.translation),
        if (grammar != null)
          Text(
            grammar,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}

/// «Нажмите, чтобы открыть перевод».
class _RevealPanel extends StatelessWidget {
  const new({required this.serbianShown, required this.onTap});

  static const _radius = BorderRadius.all(Radius.circular(20));

  final bool serbianShown;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: _radius,
        side: BorderSide(color: AppPalette.of(context).outline, width: 1.5),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: _radius,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 120),
          child: _RevealText(serbianShown: serbianShown),
        ),
      ),
    );
  }
}

class _RevealText extends StatelessWidget {
  const new({required this.serbianShown});

  final bool serbianShown;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 8,
      children: [
        Icon(Icons.visibility_outlined, color: muted, size: 28),
        Text(
          serbianShown
              ? 'Нажмите, чтобы открыть перевод'
              : 'Нажмите, чтобы открыть слово',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(color: muted),
        ),
        Text(
          serbianShown
              ? 'перевод, картинка и примеры'
              : 'сербское слово, картинка и примеры',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(color: muted),
        ),
      ],
    );
  }
}

/// What the false friend means, under its translation.
class _FalseFriendNote extends StatelessWidget {
  const new({required this.word, required this.settings});

  final Word word;

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final serbian = inScript(word.serbian, settings.script);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.falseFriendContainer,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Text(
          'Не путайте с похожим русским словом: по-сербски $serbian — '
          'это «${word.translation}».',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: palette.falseFriend),
        ),
      ),
    );
  }
}
