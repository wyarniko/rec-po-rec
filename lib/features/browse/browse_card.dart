import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/speech_button.dart';
import 'package:rec_po_rec/core/widgets/card_surface.dart';
import 'package:rec_po_rec/core/widgets/grammar_line.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
import 'package:rec_po_rec/core/widgets/word_badges.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/browse/browse_card_view.dart';
import 'package:rec_po_rec/features/browse/browse_side.dart';

/// A card of «Пролистать»: the first side of the word, as [view] says, and
/// the other side when [revealed]. A tap opens or closes the other side.
class BrowseCard extends StatelessWidget {
  const new({
    required this.word,
    required this.view,
    required this.revealed,
    required this.onTap,
    super.key,
  });

  final Word word;

  /// How the card shows the word.
  final BrowseCardView view;

  final bool revealed;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final speak = view.onSpeak;

    return Semantics(
      button: true,
      hint: revealed ? 'Закрыть ответ' : 'Открыть ответ',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: CardSurface(
          child: Stack(
            children: [
              Center(
                child: SingleChildScrollView(
                  child: _Sides(word: word, view: view, revealed: revealed),
                ),
              ),
              PositionedDirectional(
                top: -8,
                end: -8,
                child: SpeechButton(
                  text: word.serbian,
                  tooltip: 'Озвучить слово',
                  onPressed: speak == null ? null : () => speak(word),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The first side, then the other one with the photo when revealed.
class _Sides extends StatelessWidget {
  const new({required this.word, required this.view, required this.revealed});

  final Word word;

  final BrowseCardView view;

  final bool revealed;

  @override
  Widget build(BuildContext context) {
    final serbianFirst = view.firstSide == BrowseSide.serbian;
    final serbian = _SerbianSide(word: word, settings: view.settings);
    final russian = _RussianSide(word: word);

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        if (serbianFirst) serbian else russian,
        if (revealed) ...[
          const Divider(indent: 48, endIndent: 48),
          if (serbianFirst) russian else serbian,
          if (view.settings.imageTiming != ImageTiming.never)
            WordImage(path: word.imageAsset),
        ] else
          const _TapHint(),
      ],
    );
  }
}

class _SerbianSide extends StatelessWidget {
  const new({required this.word, required this.settings});

  final Word word;

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 8,
      children: [
        SerbianWordText(
          word.serbian,
          script: settings.script,
          stressIndex: word.stressIndex,
          showStress: settings.showStress,
        ),
        GrammarLine(word: word, script: settings.script),
      ],
    );
  }
}

class _RussianSide extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 12,
      children: [
        Text(
          word.translation,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(fontSize: 28),
        ),
        WordBadges(
          falseFriend: word.isFalseFriend,
          translationUnverified: word.isTranslationUnverified,
        ),
      ],
    );
  }
}

class _TapHint extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      'Нажмите, чтобы открыть ответ',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}
