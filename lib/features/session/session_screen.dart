import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';

/// The session screen: selection, learning and review on one full-screen
/// card. Placeholder until task 05 replaces it; keep the constructor.
class SessionScreen extends StatelessWidget {
  const new({required this.mode, super.key});

  final SessionMode mode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(child: Text(mode.name)),
    );
  }
}
