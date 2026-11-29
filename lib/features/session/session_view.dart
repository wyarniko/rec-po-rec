import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:rec_po_rec/core/widgets/session_top_bar.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/core/widgets/swipe_hints.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/learning/session_tab.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/features/session/card_answer.dart';
import 'package:rec_po_rec/features/session/card_notes.dart';
import 'package:rec_po_rec/features/session/goal_done_view.dart';
import 'package:rec_po_rec/features/session/input_letters_bar.dart';
import 'package:rec_po_rec/features/session/overload_dialog.dart';
import 'package:rec_po_rec/features/session/phase_header.dart';
import 'package:rec_po_rec/features/session/review_outlook.dart';
import 'package:rec_po_rec/features/session/session_card_view.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';
import 'package:rec_po_rec/features/session/session_empty_view.dart';
import 'package:rec_po_rec/features/session/swipe_labels.dart';

/// The session screen over a [SessionController]: tabs, the phase line,
/// the swipe card with its meanings, or an empty tab; «Цель выполнена»
/// when the daily target is reached; the overload warning once a day.
class SessionView extends StatefulWidget {
  const new({required this.controller, super.key});

  final SessionController controller;

  @override
  State<SessionView> createState() => _SessionViewState();
}

class _SessionViewState extends State<SessionView> {
  final _swipe = SwipeCardController();

  final _input = TextEditingController();

  /// Card the answer field was last cleared for.
  int _shownSerial = 0;

  /// Card a swipe started on. A swipe that ends after the card changed (an
  /// undo while the card flies away) answers nothing.
  int _swipeSerial = -1;

  SessionController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _shownSerial = _controller.serial;
    _controller.addListener(_onChanged);
  }

  @override
  void didUpdateWidget(SessionView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller == widget.controller) return;
    oldWidget.controller.removeListener(_onChanged);
    widget.controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => _controller.goalReached
          ? GoalDoneView(
              progress: _controller.store.dailyProgress(),
              streak: _controller.store.streak(),
              reviewsTomorrow: reviewsByTomorrow(_controller.store),
              onMore: _controller.continueAfterGoal,
              onEnough: _close,
            )
          : _SessionLayout(state: this),
    );
  }

  void _onChanged() {
    if (_shownSerial != _controller.serial) {
      _shownSerial = _controller.serial;
      _input.clear();
    }
    if (_controller.takeOverloadWarning()) unawaited(_warnOverload());
  }

  Future<void> _warnOverload() async {
    final store = _controller.store;
    final navigator = Navigator.of(context);
    final finish = await OverloadDialog.show(
      context,
      memorized: store.dailyProgress().memorized,
      reviews: reviewsByTomorrow(store),
    );
    if (finish) navigator.pop();
  }

  void _close() => Navigator.of(context).maybePop();

  void _touched() => _swipeSerial = _controller.serial;

  void _swiped(SwipeLabels labels, SwipeSide side) {
    if (_swipeSerial == _controller.serial) {
      _controller.swiped(knew: labels.knewOn(side));
    }
  }

  /// A swipe from code: screen reader actions.
  void _swipeTo(SwipeSide side) {
    _touched();
    unawaited(_swipe.swipe(side));
  }

  void _undo() {
    final knew = _controller.undo();
    if (knew == null || !_swipe.isAttached) return;
    final side = SwipeLabels.sideFor(
      knew: knew,
      inverted: _controller.store.settings.invertSwipes,
    );
    unawaited(_swipe.returnFrom(side));
  }

  void _hint() {
    final text = _controller.hint(_input.text);
    if (text == null) return;
    _input.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _SessionLayout extends StatelessWidget {
  const new({required this.state});

  final _SessionViewState state;

  @override
  Widget build(BuildContext context) {
    final controller = state._controller;
    final card = controller.card;
    final typingSerbian =
        controller.answer.isTyping && controller.target == AnswerTarget.serbian;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _TopBar(state: state),
            Expanded(
              child: card == null
                  ? SessionEmptyView(controller: controller)
                  : _CardArea(state: state, card: card),
            ),
            if (typingSerbian)
              InputLettersBar(
                controller: state._input,
                fallback: controller.defaultScript,
              ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const new({required this.state});

  final _SessionViewState state;

  @override
  Widget build(BuildContext context) {
    final controller = state._controller;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      child: SessionTopBar(
        tab: controller.tab,
        newWordsCount: controller.countOf(SessionTab.newWords),
        reviewCount: controller.countOf(SessionTab.review),
        onClose: state._close,
        onTabSelected: controller.switchTab,
        onUndo: controller.canUndo ? state._undo : null,
      ),
    );
  }
}

/// The phase line, the card and the meanings of its swipes.
class _CardArea extends StatelessWidget {
  const new({required this.state, required this.card});

  final _SessionViewState state;

  final SessionCard card;

  @override
  Widget build(BuildContext context) {
    final controller = state._controller;

    return Column(
      children: [
        PhaseHeader(
          phase: card.phase,
          portion: controller.portion,
          recalled: controller.recalledCount,
          reviewLeft: controller.reviewLeft,
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: _CardWithHints(
              state: state,
              card: card,
              labels: SwipeLabels.of(
                card.phase,
                inverted: controller.store.settings.invertSwipes,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CardWithHints extends StatelessWidget {
  const new({required this.state, required this.card, required this.labels});

  final _SessionViewState state;

  final SessionCard card;

  final SwipeLabels labels;

  @override
  Widget build(BuildContext context) {
    final answer = state._controller.answer;

    return Column(
      spacing: 12,
      children: [
        Expanded(
          child: _Card(state: state, labels: labels),
        ),
        SwipeHints(
          leftLabel: labels.left,
          rightLabel: labels.right,
          mode: _hintsMode(answer),
          inverted: labels.inverted,
        ),
        CardNotes(card: card, answer: answer, labels: labels),
      ],
    );
  }

  static SwipeHintsMode _hintsMode(CardAnswer answer) {
    if (answer.isTyping) return SwipeHintsMode.muted;

    return answer.revealed && answer.isWrong
        ? SwipeHintsMode.accentDontKnow
        : SwipeHintsMode.normal;
  }
}

/// The swipe card; screen readers get the two swipes as actions.
class _Card extends StatelessWidget {
  const new({required this.state, required this.labels});

  final _SessionViewState state;

  final SwipeLabels labels;

  @override
  Widget build(BuildContext context) {
    final controller = state._controller;
    final typing = controller.answer.isTyping;

    return Semantics(
      customSemanticsActions: typing ? null : _actions(),
      child: Listener(
        onPointerDown: (_) => state._touched(),
        child: SwipeCard(
          controller: state._swipe,
          leftLabel: labels.left,
          rightLabel: labels.right,
          inverted: labels.inverted,
          enabled: !typing,
          canSwipe: (side) => controller.allows(knew: labels.knewOn(side)),
          onBlocked: (_) => controller.refuse(),
          onSwiped: (side) => state._swiped(labels, side),
          child: KeyedSubtree(
            key: ValueKey(controller.serial),
            child: SessionCardView(
              controller: controller,
              input: state._input,
              onHint: state._hint,
            ),
          ),
        ),
      ),
    );
  }

  Map<CustomSemanticsAction, VoidCallback> _actions() => {
    for (final side in SwipeSide.values)
      CustomSemanticsAction(
        label: side == SwipeSide.left ? labels.left : labels.right,
      ): () =>
          state._swipeTo(side),
  };
}
