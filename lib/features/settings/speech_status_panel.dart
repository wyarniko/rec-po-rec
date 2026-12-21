import 'dart:async';

import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/features/settings/speech_check_button.dart';
import 'package:rec_po_rec/features/shell/panel.dart';

/// Top of «Озвучка»: which voice reads, with a check, or how to get a
/// Serbian one when no engine has it.
class SpeechStatusPanel extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final speech = SpeechScope.of(context);
    final serbian = speech.isAvailable && !speech.readsWithRussianVoice;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (speech.isAvailable) _VoicePanel(speech: speech, serbian: serbian),
        if (!serbian) const _InstallPanel(),
      ],
    );
  }
}

/// «Сербский голос найден», the engine that speaks and the check.
class _VoicePanel extends StatelessWidget {
  const new({required this.speech, required this.serbian});

  final SpeechService speech;

  final bool serbian;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 14,
        children: [
          _Heading(
            icon: serbian ? Icons.check_circle : Icons.info_outline,
            color: serbian ? palette.know : palette.falseFriend,
            title: serbian ? 'Сербский голос найден' : 'Читает русский голос',
            text: serbian
                ? speech.engine?.label ?? ''
                : 'Произношение приблизительное',
          ),
          const SpeechCheckButton(),
        ],
      ),
    );
  }
}

/// «Сербского голоса нет»: the way to install one, step by step.
class _InstallPanel extends StatelessWidget {
  const new();

  static const _steps = [
    'Откройте настройки синтеза речи и выберите движок Google',
    'Установите голосовые данные → сербский',
    'Вернитесь сюда — голос найдётся сам',
  ];

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final speech = SpeechScope.of(context);

    return Material(
      color: palette.falseFriendContainer,
      shape: const RoundedSuperellipseBorder(borderRadius: Panel.borderRadius),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            _Heading(
              icon: Icons.warning_amber_rounded,
              color: palette.falseFriend,
              title: 'Сербского голоса нет',
              text: 'Его нет ни в одном движке синтеза речи на телефоне',
            ),
            for (final (index, step) in _steps.indexed)
              _Step(number: index + 1, text: step),
            FilledButton.icon(
              onPressed: () => unawaited(speech.openSystemSettings()),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Открыть настройки речи'),
            ),
            const Text(
              'Подойдёт и любой другой движок с сербским голосом, например '
              'RHVoice.',
              style: TextStyle(fontSize: 13, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const new({
    required this.icon,
    required this.color,
    required this.title,
    required this.text,
  });

  final IconData icon;

  final Color color;

  final String title;

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 12,
      children: [
        Icon(icon, color: color, size: 28),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(text, style: const TextStyle(fontSize: 14, height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const new({required this.number, required this.text});

  final int number;

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Text(
          '$number.',
          style: TextStyle(
            fontSize: 14,
            height: 1.4,
            fontWeight: FontWeight.w700,
            color: AppPalette.of(context).falseFriend,
          ),
        ),
        Expanded(
          child: Text(text, style: const TextStyle(fontSize: 14, height: 1.4)),
        ),
      ],
    );
  }
}
