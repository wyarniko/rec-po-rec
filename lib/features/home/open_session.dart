import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/learning/session_mode.dart';
import 'package:rec_po_rec/features/session/session_screen.dart';

/// Opens a session in [mode] over the home screen.
void openSession(BuildContext context, SessionMode mode) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (context) => SessionScreen(mode: mode)),
  );
}
