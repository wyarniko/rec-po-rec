import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_service.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/core/widgets/session_top_bar.dart';
import 'package:rec_po_rec/core/widgets/swipe_card.dart';
import 'package:rec_po_rec/domain/learning/session_card.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/domain/learning/session_tab.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/script/answer_attempt.dart';
import 'package:rec_po_rec/features/session/card_grades.dart';
import 'package:rec_po_rec/features/session/goal_done_view.dart';
import 'package:rec_po_rec/features/session/input_letters_bar.dart';
import 'package:rec_po_rec/features/session/last_action_bar.dart';
import 'package:rec_po_rec/features/session/overload_dialog.dart';
import 'package:rec_po_rec/features/session/phase_header.dart';
import 'package:rec_po_rec/features/session/review_outlook.dart';
import 'package:rec_po_rec/features/session/script_text.dart';
import 'package:rec_po_rec/features/session/session_card_view.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';
import 'package:rec_po_rec/features/session/session_empty_view.dart';
import 'package:rec_po_rec/features/session/session_voice.dart';
import 'package:rec_po_rec/features/session/swipe_coach.dart';
import 'package:rec_po_rec/features/session/swipe_labels.dart';

/// The session screen over a [SessionController]: the heading (tabs only
/// when both parts have cards), the step in words, the last grade with
/// «Отменить», the swipe card with its grade buttons, or an empty part;
/// the hint about swipes on the first card of the first session; «Цель дня
/// выполнена» when the daily target is reached; the overload warning once a
/// day.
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

  /// Speech of the screen, kept to stop it when the screen closes.
  SpeechService? _speech;

  SessionController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _shownSerial = _controller.serial;
    _controller.addListener(_onChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepareSpeech());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _speech = SpeechScope.of(context);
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
    unawaited(_speech?.stop());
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
      SessionVoice.of(context).stop();
      _prepareSpeech();
    }
    if (_controller.takeOverloadWarning()) unawaited(_warnOverload());
  }

  /// With «озвучивать сразу», the words of the card on screen and of the
  /// next one are synthesized ahead, while the person answers.
  void _prepareSpeech() {
    if (!mounted) return;
    final voice = SessionVoice.of(context);
    if (!voice.speaksAtOnce) return;
    voice.prepare([
      ?_controller.card?.word.serbian,
      ?_controller.upcomingCard()?.word.serbian,
    ]);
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

  /// A swipe from code: the grade buttons and screen reader actions. It
  /// takes the path of a swipe, animation included.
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

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(child: _SessionColumn(state: state)),
          if (card != null && controller.showsGestureHint)
            Positioned.fill(
              child: SwipeCoach(
                phase: card.phase,
                labels: _labelsOf(controller, card),
                cardText: _CardFaceText(card: card),
                onDone: controller.dismissGestureHint,
              ),
            ),
        ],
      ),
    );
  }
}

/// Meanings of the swipes of [card], on the sides from the settings.
SwipeLabels _labelsOf(SessionController controller, SessionCard card) =>
    SwipeLabels.of(
      card.phase,
      inverted: controller.store.settings.invertSwipes,
    );

class _SessionColumn extends StatelessWidget {
  const new({required this.state});

  final _SessionViewState state;

  @override
  Widget build(BuildContext context) {
    final controller = state._controller;
    final card = controller.card;
    final typingSerbian =
        controller.answer.isTyping && controller.target == AnswerTarget.serbian;

    return Column(
      children: [
        _TopBar(state: state),
        if (card != null) _PhaseLine(controller: controller, card: card),
        _LastAction(state: state),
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
    );
  }
}

/// «voda — начать учить · Отменить» while there is a grade to undo. It
/// gives its room to the card while the answer is typed: the arrow in the
/// top bar undoes too.
class _LastAction extends StatelessWidget {
  const new({required this.state});

  final _SessionViewState state;

  @override
  Widget build(BuildContext context) {
    final controller = state._controller;
    final last = controller.lastSwipe;
    if (last == null || controller.answer.isTyping) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
      child: LastActionBar(
        swipe: last,
        script: controller.store.settings.script,
        onUndo: state._undo,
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
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: SessionTopBar(
        title: _title(controller),
        tab: controller.tab,
        newWordsCount: controller.countOf(SessionTab.newWords),
        reviewCount: controller.countOf(SessionTab.review),
        onClose: state._close,
        onTabSelected: controller.switchTab,
        onUndo: controller.canUndo ? state._undo : null,
      ),
    );
  }

  /// The heading when only one part of the session has cards: the part on
  /// screen, or «Занятие» when a mixed session has run out of cards.
  static String _title(SessionController controller) {
    if (controller.mode == SessionMode.mixed && controller.card == null) {
      return 'Занятие';
    }

    return _partOf(controller) == SessionTab.newWords
        ? 'Новые слова'
        : 'Повторение';
  }

  static SessionTab _partOf(SessionController controller) =>
      switch (controller.mode) {
        SessionMode.newWords => SessionTab.newWords,
        SessionMode.review => SessionTab.review,
        SessionMode.mixed => controller.tab,
      };
}

/// The step of the session in words.
class _PhaseLine extends StatelessWidget {
  const new({required this.controller, required this.card});

  final SessionController controller;

  final SessionCard card;

  @override
  Widget build(BuildContext context) {
    return PhaseHeader(
      phase: card.phase,
      portion: controller.portion,
      recalled: controller.recalledCount,
      reviewLeft: controller.reviewLeft,
    );
  }
}

/// The card and its grade buttons; the buttons give way to the keyboard
/// while the answer is typed.
class _CardArea extends StatelessWidget {
  const new({required this.state, required this.card});

  final _SessionViewState state;

  final SessionCard card;

  @override
  Widget build(BuildContext context) {
    final controller = state._controller;
    final answer = controller.answer;
    final labels = _labelsOf(controller, card);

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 12, 20, answer.isTyping ? 12 : 0),
            child: _Card(state: state, labels: labels),
          ),
        ),
        if (!answer.isTyping)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: CardGrades(
              card: card,
              answer: answer,
              labels: labels,
              onGrade: state._swipeTo,
            ),
          ),
      ],
    );
  }
}

/// The swipe card; screen readers get the two swipes as actions. A closed
/// card in learning and review is not graded yet: a swipe opens it, and its
/// tint says so.
class _Card extends StatelessWidget {
  const new({required this.state, required this.labels});

  /// Tint of a swipe that opens the card instead of grading it.
  static const _opens = 'Показать ответ';

  final _SessionViewState state;

  final SwipeLabels labels;

  @override
  Widget build(BuildContext context) {
    final controller = state._controller;
    final typing = controller.answer.isTyping;
    final grades = controller.canGrade;

    return Semantics(
      customSemanticsActions: typing ? null : _actions(grades: grades),
      child: Listener(
        onPointerDown: (_) => state._touched(),
        child: SwipeCard(
          controller: state._swipe,
          leftLabel: grades ? labels.left : _opens,
          rightLabel: grades ? labels.right : _opens,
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

  Map<CustomSemanticsAction, VoidCallback> _actions({required bool grades}) {
    if (!grades) {
      return {
        const CustomSemanticsAction(label: _opens): state._controller.reveal,
      };
    }

    return {
      for (final side in SwipeSide.values)
        CustomSemanticsAction(
          label: side == SwipeSide.left ? labels.left : labels.right,
        ): () =>
            state._swipeTo(side),
    };
  }
}

/// What the card on screen shows first, for the picture in the hint.
class _CardFaceText extends StatelessWidget {
  const new({required this.card});

  final SessionCard card;

  @override
  Widget build(BuildContext context) {
    final serbian = card.direction == Direction.recognition;
    final script = AppStoreScope.read(context).settings.script;

    return Text(
      serbian ? inScript(card.word.serbian, script) : card.word.translation,
      style: TextStyle(
        fontFamily: serbian
            ? AppTheme.serbianFontFamily
            : AppTheme.uiFontFamily,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}
