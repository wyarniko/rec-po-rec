import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/app_store_user_content.dart';
import 'package:rec_po_rec/app/speech_button.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/empty_state.dart';
import 'package:rec_po_rec/core/widgets/examples_list.dart';
import 'package:rec_po_rec/core/widgets/forms_block.dart';
import 'package:rec_po_rec/core/widgets/grammar_line.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
import 'package:rec_po_rec/core/widgets/word_badges.dart';
import 'package:rec_po_rec/core/widgets/word_image.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/dictionary_routes.dart';
import 'package:rec_po_rec/features/dictionary/menu_row.dart';
import 'package:rec_po_rec/features/dictionary/muted_text.dart';
import 'package:rec_po_rec/features/dictionary/rounded_panel.dart';
import 'package:rec_po_rec/features/dictionary/screen_back_button.dart';
import 'package:rec_po_rec/features/dictionary/settings_speech.dart';
import 'package:rec_po_rec/features/dictionary/word_action.dart';
import 'package:rec_po_rec/features/dictionary/word_actions.dart';
import 'package:rec_po_rec/features/dictionary/word_card_buttons.dart';
import 'package:rec_po_rec/features/dictionary/word_state_card.dart';

/// The card of a word under the title of its category: Serbian large, the
/// signed translation, the grammar line with a link to the aspect pair, the
/// marks, the state and the next review, «Править» and «Пометить ошибку»,
/// the photo, the forms (open) and the examples. The top bar has speech
/// and the menu: «Удалить» or «Скрыть», «Вернуть исходное».
class WordDetailsScreen extends StatelessWidget {
  const new({required this.wordId, super.key});

  final String wordId;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final word = store.catalog.wordById(wordId);
    if (word == null) return _MissingWord(wordId: wordId);
    final settings = store.settings;

    return Scaffold(
      appBar: AppBar(
        leading: const ScreenBackButton(),
        titleSpacing: 0,
        title: _CategoryTitle(word: word),
        actions: [
          _SpeakWordButton(word: word, settings: settings),
          _WordMenuButton(word: word),
          const SizedBox(width: 4),
        ],
      ),
      body: _WordBody(word: word, settings: settings),
    );
  }
}

class _WordBody extends StatelessWidget {
  const new({required this.word, required this.settings});

  final Word word;

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
      children: [
        _Header(word: word, settings: settings),
        const SizedBox(height: 16),
        WordStateCard(wordId: word.id),
        const SizedBox(height: 12),
        WordCardButtons(word: word),
        _Photo(word: word, timing: settings.imageTiming),
        _FormsCard(word: word, script: settings.script),
        _Examples(word: word, settings: settings),
      ],
    );
  }
}

class _SpeakWordButton extends StatelessWidget {
  const new({required this.word, required this.settings});

  final Word word;

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final speech = SpeechScope.of(context);

    return SpeechButton(
      text: word.serbian,
      tooltip: 'Озвучить слово',
      onPressed: speech.isAvailable
          ? () => speech.say(word.serbian, settings)
          : null,
    );
  }
}

class _Header extends StatelessWidget {
  const new({required this.word, required this.settings});

  final Word word;

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final catalog = AppStoreScope.of(context).catalog;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        SerbianWordText(
          word.serbian,
          script: settings.script,
          stressIndex: word.stressIndex,
          showStress: settings.showStress,
          textAlign: TextAlign.start,
        ),
        const SizedBox(height: 6),
        _Translation(word: word),
        GrammarLine(
          word: word,
          aspectPair: catalog.aspectPair(word.id),
          onAspectPairTap: (id) => openWordDetails(context, id),
          script: settings.script,
        ),
        _Marks(word: word),
      ],
    );
  }
}

/// The title of the first category of the word, or nothing.
class _CategoryTitle extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final catalog = AppStoreScope.of(context).catalog;
    final categories = word.categoryIds.map(catalog.categoryById).nonNulls;

    return Text(
      categories.firstOrNull?.title ?? '',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

/// «Перевод» over the translation, in the interface font: Lora is only for
/// Serbian text.
class _Translation extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        const MutedText('Перевод'),
        Text(
          word.translation,
          style: const TextStyle(
            fontFamily: AppTheme.uiFontFamily,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _Marks extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    if (!word.isFalseFriend && !word.isTranslationUnverified) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: WordBadges(
        falseFriend: word.isFalseFriend,
        translationUnverified: word.isTranslationUnverified,
      ),
    );
  }
}

/// The photo, shipped or the person's own, unless «когда показывать
/// картинку» is «никогда».
class _Photo extends StatelessWidget {
  const new({required this.word, required this.timing});

  static const double height = 200;

  final Word word;

  final ImageTiming timing;

  @override
  Widget build(BuildContext context) {
    if (timing == ImageTiming.never || word.imageAsset == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: WordImage(
        path: word.imageAsset,
        height: height,
        semanticLabel: word.translation,
      ),
    );
  }
}

class _FormsCard extends StatelessWidget {
  const new({required this.word, required this.script});

  final Word word;

  final ScriptMode script;

  @override
  Widget build(BuildContext context) {
    if (word.forms.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: RoundedPanel(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: FormsBlock(
          tables: word.forms,
          script: script,
          initiallyExpanded: true,
        ),
      ),
    );
  }
}

class _Examples extends StatelessWidget {
  const new({required this.word, required this.settings});

  final Word word;

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    if (word.examples.isEmpty) return const SizedBox.shrink();
    final speech = SpeechScope.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          const _ExamplesHeader(),
          RoundedPanel(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 4, 6),
            child: ExamplesList(
              examples: word.examples,
              word: word.serbian,
              script: settings.script,
              speakButton: (example, onPressed) =>
                  SpeechButton(text: example.serbian, onPressed: onPressed),
              onSpeak: speech.isAvailable
                  ? (example) => speech.say(example.serbian, settings)
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamplesHeader extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            'Примеры',
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        const MutedText('нажмите для перевода'),
      ],
    );
  }
}

class _WordMenuButton extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<WordAction>(
      tooltip: 'Ещё',
      icon: const Icon(Icons.more_vert),
      onSelected: (action) => WordActions.run(context, word, action),
      itemBuilder: (context) => [
        for (final action in WordAction.menuOf(word))
          PopupMenuItem(
            value: action,
            child: MenuRow(icon: action.icon, label: action.label),
          ),
      ],
    );
  }
}

/// A word that was deleted or hidden while its card was open, or a link to
/// a word that is not in the dictionary.
class _MissingWord extends StatelessWidget {
  const new({required this.wordId});

  final String wordId;

  @override
  Widget build(BuildContext context) {
    final store = AppStoreScope.of(context);
    final hidden = store.catalog.hiddenWords.any((word) => word.id == wordId);

    return Scaffold(
      appBar: AppBar(leading: const ScreenBackButton()),
      body: EmptyState(
        title: hidden ? 'Слово скрыто' : 'Такого слова нет в словаре',
        icon: Icons.visibility_off_outlined,
        actionLabel: hidden ? 'Вернуть слово' : null,
        onAction: () => store.restoreWord(wordId),
      ),
    );
  }
}
