import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/domain/script/answer_check.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';
import 'package:rec_po_rec/features/session/russian_plural.dart';
import 'package:rec_po_rec/features/session/script_text.dart';

/// The answer typed or picked, on the open card: «Неверно · 3 попытки из 3
/// · Вы ввели: ~~abc~~» on `errorContainer`, or «Верно · Вы ввели: voda».
/// Draws nothing when the card was opened without an attempt.
class AnswerBanner extends StatelessWidget {
  const new({
    required this.answer,
    required this.target,
    required this.script,
    super.key,
  });

  final CardAnswer answer;

  /// What was answered: the Serbian word or the translation.
  final AnswerTarget target;

  final ScriptMode script;

  @override
  Widget build(BuildContext context) {
    final given = _given();
    if (given == null) return const SizedBox.shrink();
    final wrong = answer.isWrong;
    final scheme = Theme.of(context).colorScheme;
    final palette = AppPalette.of(context);
    final color = wrong ? scheme.error : palette.know;

    return Semantics(
      container: true,
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: wrong ? scheme.errorContainer : palette.knowContainer,
          borderRadius: const BorderRadius.all(Radius.circular(16)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            spacing: 10,
            children: [
              Icon(wrong ? Icons.close : Icons.check, color: color, size: 22),
              Expanded(
                child: _texts(given, wrong: wrong, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// «Неверно · 3 попытки из 3» over «Вы ввели: abc».
  Widget _texts(String given, {required bool wrong, required Color color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        _Caption(_caption(), color: color),
        _GivenLine(
          lead: answer.hasChosen ? 'Вы выбрали: ' : 'Вы ввели: ',
          text: given,
          wrong: wrong,
          color: color,
          target: target,
        ),
      ],
    );
  }

  String? _given() {
    final form = answer.chosenForm;
    if (form != null) return inScript(form, script);
    final chosen = answer.chosen;
    if (chosen == null) return answer.typed;

    return target == AnswerTarget.serbian
        ? inScript(chosen.serbian, script)
        : chosen.translation;
  }

  String _caption() {
    if (!answer.isWrong) {
      return answer.verdict == AnswerVerdict.correctWithoutDiacritics &&
              !answer.hasChosen
          ? 'Засчитано без диакритики'
          : 'Верно';
    }
    if (answer.hasChosen) return 'Неверно';

    return 'Неверно · ${countOf(answer.wrongAttempts, attemptForms)} '
        'из ${CardAnswer.maxAttempts}';
  }
}

class _Caption extends StatelessWidget {
  const new(this.text, {required this.color});

  final String text;

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
    );
  }
}

/// «Вы ввели: » and the answer, struck through when wrong.
class _GivenLine extends StatelessWidget {
  const new({
    required this.lead,
    required this.text,
    required this.wrong,
    required this.color,
    required this.target,
  });

  final String lead;

  final String text;

  final bool wrong;

  final Color color;

  final AnswerTarget target;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium
        ?.copyWith(fontSize: 15, color: color);

    return Row(
      children: [
        Text(lead, style: style),
        Flexible(
          child: Text(
            text,
            semanticsLabel: wrong ? 'неверно: $text' : text,
            style: style?.copyWith(
              fontFamily: target == AnswerTarget.serbian
                  ? AppTheme.serbianFontFamily
                  : AppTheme.uiFontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
              decoration: wrong ? TextDecoration.lineThrough : null,
              decorationColor: color,
              decorationThickness: 2,
            ),
          ),
        ),
      ],
    );
  }
}
