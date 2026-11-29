import 'package:flutter/widgets.dart';
import 'package:rec_po_rec/features/session/session_voice.dart';

/// Speaks [latin] once when [child] first appears, if «озвучивать сразу»
/// is on and [enabled]: the Serbian word has just become visible.
class AutoSpeak extends StatefulWidget {
  const new({
    required this.latin,
    required this.child,
    this.enabled = true,
    super.key,
  });

  final String latin;

  final bool enabled;

  final Widget child;

  @override
  State<AutoSpeak> createState() => _AutoSpeakState();
}

class _AutoSpeakState extends State<AutoSpeak> {
  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _speak());
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;

  void _speak() {
    if (!mounted) return;
    final voice = SessionVoice.of(context);
    if (voice.speaksAtOnce) voice.speak(widget.latin);
  }
}
