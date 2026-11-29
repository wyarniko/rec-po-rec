import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/core/widgets/empty_state.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/browse/browse_card.dart';
import 'package:rec_po_rec/features/browse/browse_card_view.dart';
import 'package:rec_po_rec/features/browse/browse_options.dart';
import 'package:rec_po_rec/features/dictionary/screen_back_button.dart';

/// «Пролистать»: the cards one by one, swiped sideways; a tap opens the
/// other side, the counter shows «N из M». Nothing is written to progress
/// or the answer log.
class BrowseScreen extends StatefulWidget {
  const new({required this.words, required this.options, super.key});

  final List<Word> words;

  final BrowseOptions options;

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final _pages = PageController();

  /// Words whose card the person turned, against [BrowseOptions.revealImmediately].
  final _turned = <String>{};

  var _index = 0;

  SpeechService? _speech;

  @override
  void initState() {
    super.initState();
    if (widget.options.autoSpeak) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _speakAt(0));
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _speech = SpeechScope.of(context);
  }

  @override
  void dispose() {
    _pages.dispose();
    unawaited(_speech?.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = widget.words;
    final settings = AppStoreScope.of(context).settings;
    final speech = SpeechScope.of(context);
    final view = BrowseCardView(
      firstSide: widget.options.firstSide,
      settings: settings,
      onSpeak: speech.isAvailable ? _speak : null,
    );

    return Scaffold(
      appBar: AppBar(
        leading: const ScreenBackButton.close(),
        titleSpacing: 0,
        title: Text(
          words.isEmpty ? 'Пролистать' : '${_index + 1} из ${words.length}',
        ),
      ),
      body: words.isEmpty
          ? const EmptyState(title: 'Под условия не подходит ни одно слово')
          : PageView.builder(
              controller: _pages,
              itemCount: words.length,
              onPageChanged: _onPage,
              itemBuilder: (context, index) =>
                  _Page(word: words[index], view: view, state: this),
            ),
    );
  }

  bool _isRevealed(Word word) =>
      widget.options.revealImmediately != _turned.contains(word.id);

  void _turn(Word word) => setState(() {
    if (!_turned.remove(word.id)) _turned.add(word.id);
  });

  void _onPage(int index) {
    setState(() => _index = index);
    if (widget.options.autoSpeak) _speakAt(index);
  }

  void _speakAt(int index) {
    if (index < widget.words.length && mounted) _speak(widget.words[index]);
  }

  void _speak(Word word) {
    final speech = _speech;
    if (speech == null || !speech.isAvailable) return;
    final settings = AppStoreScope.read(context).settings;
    unawaited(
      speech.speak(
        word.serbian,
        rate: settings.speechRate,
        voiceName: settings.voiceName,
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const new({required this.word, required this.view, required this.state});

  final Word word;

  final BrowseCardView view;

  final _BrowseScreenState state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: BrowseCard(
        word: word,
        view: view,
        revealed: state._isRevealed(word),
        onTap: () => state._turn(word),
      ),
    );
  }
}
