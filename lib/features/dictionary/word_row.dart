import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/app/speech_button.dart';
import 'package:rec_po_rec/core/theme/app_theme.dart';
import 'package:rec_po_rec/domain/model/learning.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/dictionary/settings_speech.dart';
import 'package:rec_po_rec/features/dictionary/word_state_labels.dart';

/// A word in a dense list: the icon of its state, [child] with its texts
/// and a speak button. While words are being picked, a checkbox stands in
/// for the icon.
class WordRow extends StatelessWidget {
  const new({
    required this.word,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.picked,
    super.key,
  });

  final Word word;

  /// Serbian and Russian texts of the word.
  final Widget child;

  final VoidCallback onTap;

  final VoidCallback? onLongPress;

  /// Whether the word is picked; `null` when words are not being picked.
  final bool? picked;

  @override
  Widget build(BuildContext context) {
    final isPicked = picked;
    final state = AppStoreScope.of(context).stateOf(word.id);

    return Material(
      color: isPicked ?? false
          ? GlassStyle.of(context).lens
          : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 4, 8),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  child: isPicked == null
                      ? _StateIcon(state)
                      : _PickBox(picked: isPicked),
                ),
                Expanded(child: child),
                if (isPicked == null) _SpeakButton(word: word),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The state by its icon; a screen reader hears its name.
class _StateIcon extends StatelessWidget {
  const new(this.state);

  final LearningState state;

  @override
  Widget build(BuildContext context) {
    return Icon(
      WordStateLabels.iconOf(state),
      size: 20,
      color: WordStateColors.of(context).foregroundOf(state),
      semanticLabel: WordStateLabels.of(state),
    );
  }
}

/// Shows the pick; the whole row takes the tap.
class _PickBox extends StatelessWidget {
  const new({required this.picked});

  final bool picked;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: picked,
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: Checkbox(value: picked, onChanged: (_) {}),
        ),
      ),
    );
  }
}

class _SpeakButton extends StatelessWidget {
  const new({required this.word});

  final Word word;

  @override
  Widget build(BuildContext context) {
    final speech = SpeechScope.of(context);
    final settings = AppStoreScope.of(context).settings;

    return SpeechButton(
      text: word.serbian,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      onPressed: speech.isAvailable
          ? () => speech.say(word.serbian, settings)
          : null,
    );
  }
}
