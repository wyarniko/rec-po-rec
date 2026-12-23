import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/speak_button.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/example.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// Up to [maxCount] examples of a word. The studied word is highlighted in
/// each sentence; a tap on an example opens its translation and speech.
///
/// Sentences follow [script]: Cyrillic for [ScriptMode.cyrillicOnly], Latin
/// otherwise.
class ExamplesList extends StatelessWidget {
  const new({
    required this.examples,
    required this.word,
    this.script = ScriptMode.both,
    this.onSpeak,
    this.speakButton,
    super.key,
  });

  static const maxCount = 3;

  final List<Example> examples;

  /// The studied word in Latin script. It is found in a sentence ignoring
  /// case and diacritics; an inflected form is found by the stem (the word
  /// without its last letter).
  final String word;

  final ScriptMode script;

  /// Speaks an example; `null` hides the speak buttons.
  final ValueChanged<Example>? onSpeak;

  /// Builds the speak button of an example, for a button that shows how
  /// its sound is coming; a plain [SpeakButton] when `null`.
  final ExampleSpeakButtonBuilder? speakButton;

  @override
  Widget build(BuildContext context) {
    if (examples.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, example) in examples.take(maxCount).indexed)
          _ExampleTile(
            key: ValueKey((index, example)),
            example: example,
            word: word,
            script: script,
            onSpeak: onSpeak,
            speakButton: speakButton,
          ),
      ],
    );
  }
}

class _ExampleTile extends StatefulWidget {
  const new({
    required this.example,
    required this.word,
    required this.script,
    required this.onSpeak,
    required this.speakButton,
    super.key,
  });

  final Example example;

  final String word;

  final ScriptMode script;

  final ValueChanged<Example>? onSpeak;

  final ExampleSpeakButtonBuilder? speakButton;

  @override
  State<_ExampleTile> createState() => _ExampleTileState();
}

class _ExampleTileState extends State<_ExampleTile> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      expanded: _revealed,
      onTapHint: _revealed ? 'скрыть перевод' : 'показать перевод',
      child: _tile(),
    );
  }

  Widget _tile() {
    return InkWell(
      onTap: _toggle,
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  _Sentence(widget.example.serbian, widget.word, widget.script),
                  if (_revealed) _Translation(widget.example.russian),
                ],
              ),
            ),
            if (_revealed) _speakButton() else const _Fold(),
          ],
        ),
      ),
    );
  }

  Widget _speakButton() {
    final speak = widget.onSpeak;
    final build = widget.speakButton;
    if (speak == null || build == null) {
      return SpeakButton(
        onPressed: speak == null ? null : () => speak(widget.example),
      );
    }

    return build(widget.example, () => speak(widget.example));
  }

  void _toggle() => setState(() => _revealed = !_revealed);
}

/// A Serbian sentence with the studied word in bold.
class _Sentence extends StatelessWidget {
  const new(this.latin, this.word, this.script);

  final String latin;

  final String word;

  final ScriptMode script;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final style = _style(scheme.onSurface);
    final cyrillic = script == ScriptMode.cyrillicOnly;
    final text = cyrillic ? Transliterator.toCyrillic(latin) : latin;
    final range = _findWord(latin, word);
    if (range == null) return Text(text, style: style);
    final (start, end) = cyrillic ? _toCyrillic(range, text.length) : range;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, start)),
          TextSpan(
            text: text.substring(start, end),
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: scheme.primary,
            ),
          ),
          TextSpan(text: text.substring(end)),
        ],
      ),
      style: style,
    );
  }

  TextStyle _style(Color color) => TextStyle(
    fontFamily: AppTheme.serbianFontFamily,
    fontSize: 17,
    height: 1.35,
    color: color,
  );

  (int, int) _toCyrillic((int, int) range, int length) => (
    math.min(Transliterator.cyrillicIndex(latin, range.$1), length),
    math.min(Transliterator.cyrillicIndex(latin, range.$2), length),
  );
}

class _Translation extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      text,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// The arrow of a folded example, where its speak button opens.
class _Fold extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 48,
      child: Icon(
        Icons.expand_more,
        size: 20,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Letters that match their plain Latin letter when searching.
const _plainLetters = {'š': 's', 'đ': 'd', 'č': 'c', 'ć': 'c', 'ž': 'z'};

final _letter = RegExp(r'\p{L}', unicode: true);

/// Range of [word] in [sentence], extended to the end of the word form.
(int, int)? _findWord(String sentence, String word) {
  final text = _fold(sentence);
  final target = _fold(word.trim());
  if (target.isEmpty) return null;
  final stem = _stem(target);

  return _findForm(text, target) ??
      (stem == null ? null : _findForm(text, stem));
}

/// The word without its last letter; `null` for short words and phrases.
String? _stem(String word) => word.length < 4 || word.contains(' ')
    ? null
    : word.substring(0, word.length - 1);

/// First occurrence of [start] at the beginning of a word in [text], up to
/// the end of that word.
(int, int)? _findForm(String text, String start) {
  var index = text.indexOf(start);
  while (index >= 0) {
    if (index == 0 || !_isLetter(text[index - 1])) {
      return (index, _wordEnd(text, index + start.length));
    }
    index = text.indexOf(start, index + 1);
  }

  return null;
}

int _wordEnd(String text, int from) {
  var end = from;
  while (end < text.length && _isLetter(text[end])) {
    end += 1;
  }

  return end;
}

bool _isLetter(String char) => _letter.hasMatch(char);

/// Lower case without diacritics; keeps the length, so indexes match.
String _fold(String text) => text.split('').map(_foldLetter).join();

String _foldLetter(String char) {
  final lower = char.toLowerCase();

  return lower.length == 1 ? _plainLetters[lower] ?? lower : char;
}

/// Builds the speak button of [example]; [onPressed] speaks it.
typedef ExampleSpeakButtonBuilder = Widget Function(
  Example example,
  VoidCallback onPressed,
);
