import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_button.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/examples_list.dart';
import 'package:rec_po_rec/core/widgets/grammar_line.dart';
import 'package:rec_po_rec/core/widgets/reveal_button.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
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
/// the language chosen in settings with its grammar line and speech; «Показать
/// перевод» (or a tap anywhere) opens the translation, the photo and the
/// examples. A false friend says at once why «Уже знаю» waits for the
/// translation.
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
        _RevealArea(
          serbianShown: serbian,
          falseFriend: word.isFalseFriend,
          onReveal: onReveal,
        ),
      ],
    );
  }
}

/// The false friend warning and «Показать перевод».
class _RevealArea extends StatelessWidget {
  const new({
    required this.serbianShown,
    required this.falseFriend,
    required this.onReveal,
  });

  final bool serbianShown;

  final bool falseFriend;

  final VoidCallback onReveal;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (falseFriend) const _FalseFriendWarning(),
        RevealButton(
          title: serbianShown ? 'Показать перевод' : 'Показать слово',
          subtitle: serbianShown
              ? 'перевод, картинка и примеры'
              : 'сербское слово, картинка и примеры',
          onPressed: onReveal,
        ),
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
            speakButton: (example, onPressed) =>
                SpeechButton(text: example.serbian, onPressed: onPressed),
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
          SpeechButton(
            text: word.serbian,
            onPressed: SessionVoice.of(context).action(word.serbian),
          ),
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

/// Why «Уже знаю» waits on a closed false friend.
class _FalseFriendWarning extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return _Plaque(
      icon: Icons.info_outline,
      text:
          'Похоже на русское слово, но значит другое. Откройте перевод — '
          'тогда можно отметить «Уже знаю».',
      color: palette.falseFriend,
      background: palette.falseFriendContainer,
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

    return _Plaque(
      icon: Icons.info_outline,
      text:
          'Не путайте с похожим русским словом: по-сербски $serbian — '
          'это «${word.translation}».',
      color: palette.falseFriend,
      background: palette.falseFriendContainer,
    );
  }
}

/// A note in the false friend colors with an icon.
class _Plaque extends StatelessWidget {
  const new({
    required this.icon,
    required this.text,
    required this.color,
    required this.background,
  });

  final IconData icon;

  final String text;

  final Color color;

  final Color background;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Icon(icon, size: 22, color: color),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
