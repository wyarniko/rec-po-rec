import 'package:flutter/material.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/domain/script/answer_check.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';
import 'package:rec_po_rec/features/session/russian_plural.dart';
import 'package:rec_po_rec/features/session/script_text.dart';

/// The answer typed or picked, on the open card: a wrong one is struck
/// through on `errorContainer`; a right one is confirmed. Draws nothing
/// when the card was opened with «Показать» without an attempt.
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

    return DecoratedBox(
      decoration: BoxDecoration(
        color: wrong ? scheme.errorContainer : palette.knowContainer,
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          spacing: 10,
          children: [
            Icon(wrong ? Icons.close : Icons.check, color: color, size: 20),
            Expanded(child: _Caption(_caption(), color: color)),
            Flexible(
              child: _Given(given, wrong: wrong, color: color, target: target),
            ),
          ],
        ),
      ),
    );
  }

  String? _given() {
    final chosen = answer.chosen;
    if (chosen == null) return answer.typed;

    return target == AnswerTarget.serbian
        ? inScript(chosen.serbian, script)
        : chosen.translation;
  }

  String _caption() {
    if (!answer.isWrong) {
      return answer.verdict == AnswerVerdict.correctWithoutDiacritics &&
              answer.chosen == null
          ? 'Засчитано без диакритики'
          : 'Верно';
    }
    if (answer.chosen != null) return 'Ваш ответ';
    final attempts = answer.wrongAttempts;

    return 'Ваш ответ · ${countOf(attempts, attemptForms)} '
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

class _Given extends StatelessWidget {
  const new(
    this.text, {
    required this.wrong,
    required this.color,
    required this.target,
  });

  final String text;

  final bool wrong;

  final Color color;

  final AnswerTarget target;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.end,
      semanticsLabel: wrong ? 'неверно: $text' : text,
      style: TextStyle(
        fontFamily: target == AnswerTarget.serbian
            ? AppTheme.serbianFontFamily
            : null,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: color,
        decoration: wrong ? TextDecoration.lineThrough : null,
        decorationColor: color,
        decorationThickness: 2,
      ),
    );
  }
}
