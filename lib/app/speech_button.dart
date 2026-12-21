import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/core/widgets/speak_button.dart';

/// A [SpeakButton] for [text] that follows its sound: a spinner while the
/// sound of [text] is being prepared, and a tap then cancels it. Hidden when
/// [onPressed] is `null`.
class SpeechButton extends StatelessWidget {
  const new({
    required this.text,
    required this.onPressed,
    this.tooltip = 'Озвучить',
    this.color,
    super.key,
  });

  /// The Serbian text, in Latin, that [onPressed] speaks.
  final String text;

  final VoidCallback? onPressed;

  /// Label for screen readers and the long-press tooltip.
  final String tooltip;

  /// Color of the icon; the accent when `null`.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final speak = onPressed;
    if (speak == null) return SpeakButton(onPressed: null, tooltip: tooltip);
    final speech = SpeechScope.of(context);

    return ValueListenableBuilder<SpeechStatus>(
      valueListenable: speech.status,
      builder: (context, status, _) => SpeakButton(
        onPressed: status.preparing == text
            ? () => unawaited(speech.stop())
            : speak,
        preparing: status.preparing == text,
        tooltip: tooltip,
        color: color,
      ),
    );
  }
}
