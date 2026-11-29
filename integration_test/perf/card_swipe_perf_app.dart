import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/card_surface.dart';
import 'package:rec_po_rec/core/widgets/grade_buttons.dart';
import 'package:rec_po_rec/core/widgets/serbian_word_text.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';

/// Screen of the swipe perf test: a [SwipeCard] over a card with a large
/// word, laid out like the session screen. Every swipe shows the next word.
class CardSwipePerfApp extends StatefulWidget {
  const new({super.key});

  /// Words from the documentation only; stress from `vòda` and `rúka`.
  static const List<(String, String, int?)> words = [
    ('voda', 'вода', 1),
    ('ruka', 'рука', 1),
    ('ponos', 'гордость', null),
    ('slovo', 'буква', null),
    ('stolica', 'стул', null),
    ('pisati', 'писать', null),
    ('napisati', 'написать', null),
    ('Dobar dan', 'добрый день', null),
    ('injekcija', 'инъекция', null),
  ];

  @override
  State<CardSwipePerfApp> createState() => _CardSwipePerfAppState();
}

class _CardSwipePerfAppState extends State<CardSwipePerfApp> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    const words = CardSwipePerfApp.words;
    final (serbian, russian, stress) = words[_index % words.length];

    return MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              spacing: 16,
              children: [
                Expanded(
                  child: SwipeCard(
                    leftLabel: 'знаю',
                    rightLabel: 'не знаю',
                    onSwiped: _next,
                    child: _WordCard(serbian, russian, stress),
                  ),
                ),
                GradeButtons(
                  leftLabel: 'знаю',
                  rightLabel: 'не знаю',
                  onPressed: _next,
                  caption: 'или смахните карточку',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _next(SwipeSide side) => setState(() => _index += 1);
}

class _WordCard extends StatelessWidget {
  const new(this.serbian, this.russian, this.stress);

  final String serbian;

  final String russian;

  final int? stress;

  @override
  Widget build(BuildContext context) {
    return CardSurface(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 24,
          children: [
            SerbianWordText(serbian, stressIndex: stress),
            Text(russian, style: Theme.of(context).textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}
