import 'package:flutter/material.dart';
import 'package:rec_po_rec/app/app_store_scope.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/features/session/session_controller.dart';
import 'package:rec_po_rec/features/session/session_view.dart';

/// The session screen: selection, learning and review on one full-screen
/// card (`docs/product/learning.md`, «Сессия»). Opened from the home screen
/// with the [mode] chosen there; the session lives as long as the screen.
class SessionScreen extends StatefulWidget {
  const new({required this.mode, super.key});

  final SessionMode mode;

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  SessionController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= SessionController(
      store: AppStoreScope.read(context),
      mode: widget.mode,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return controller == null
        ? const SizedBox.shrink()
        : SessionView(controller: controller);
  }
}
