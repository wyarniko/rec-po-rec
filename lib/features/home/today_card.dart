import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/features/home/goal_line.dart';
import 'package:rec_po_rec/features/home/home_plan.dart';
import 'package:rec_po_rec/features/home/open_session.dart';
import 'package:rec_po_rec/features/shell/caption_text.dart';
import 'package:rec_po_rec/features/shell/panel.dart';

/// «Сегодня»: the plan in words, the daily goal and the one filled button
/// of the screen, «Начать занятие», which starts the mixed session. When
/// the session has both review and new words, text buttons start only one
/// of them.
class TodayCard extends StatelessWidget {
  const new({required this.plan, super.key});

  final HomePlan plan;

  @override
  Widget build(BuildContext context) {
    // Text buttons reach into the side padding, so their labels line up
    // with the text above.
    return Panel(
      bordered: true,
      padding: const EdgeInsets.fromLTRB(12, 18, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: _Plan(plan),
          ),
          if (plan.offersParts)
            _Parts(dueWords: plan.dueWords)
          else
            const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// «СЕГОДНЯ», the plan, the daily goal and «Начать занятие».
class _Plan extends StatelessWidget {
  const new(this.plan);

  final HomePlan plan;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CaptionText('Сегодня'),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            plan.headline,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        const SizedBox(height: 16),
        GoalLine(progress: plan.progress),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () => openSession(context, SessionMode.mixed),
          child: const Text('Начать занятие'),
        ),
      ],
    );
  }
}

/// «Только повторение · 18» and «Только новые».
class _Parts extends StatelessWidget {
  const new({required this.dueWords});

  final int dueWords;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: _PartButton(
              label: 'Только повторение · $dueWords',
              mode: SessionMode.review,
            ),
          ),
          const _PartButton(label: 'Только новые', mode: SessionMode.newWords),
        ],
      ),
    );
  }
}

/// A text button that starts only one part of the session.
class _PartButton extends StatelessWidget {
  const new({required this.label, required this.mode});

  final String label;

  final SessionMode mode;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: () => openSession(context, mode),
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8),
      ),
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
