import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/speak_button.dart';
import 'package:rec_po_rec/features/dictionary/settings_speech.dart';

/// «Проверить: «Dobar dan»»: speaks a phrase the way words are spoken.
/// While its sound is being prepared a spinner shows, and a tap cancels
/// it.
class SpeechCheckButton extends StatelessWidget {
  const new({super.key});

  static const _phrase = 'Dobar dan';

  @override
  Widget build(BuildContext context) {
    final speech = SpeechScope.of(context);
    final settings = AppStoreScope.of(context).settings;

    return ValueListenableBuilder<SpeechStatus>(
      valueListenable: speech.status,
      builder: (context, status, _) => status.preparing == _phrase
          ? FilledButton.tonalIcon(
              onPressed: () => unawaited(speech.stop()),
              style: AppTheme.tonal(context),
              icon: const _Spinner(),
              label: const Text(SpeakButton.preparingLabel),
            )
          : FilledButton.tonalIcon(
              onPressed: () => unawaited(speech.say(_phrase, settings)),
              style: AppTheme.tonal(context),
              icon: const Icon(Icons.volume_up_outlined),
              label: const Text('Проверить: «$_phrase»'),
            ),
    );
  }
}

/// A spinner the size of the icon of a button.
class _Spinner extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 18,
      child: CircularProgressIndicator(strokeWidth: 2.5),
    );
  }
}
