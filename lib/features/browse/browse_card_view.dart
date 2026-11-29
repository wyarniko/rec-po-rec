import 'package:flutter/foundation.dart';
import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/model/word.dart';
import 'package:rec_po_rec/features/browse/browse_side.dart';

/// Settings of every card in one run of «Пролистать».
@immutable
class BrowseCardView {
  const new({required this.firstSide, required this.settings, this.onSpeak});

  final BrowseSide firstSide;

  final AppSettings settings;

  /// Speaks a word; `null` hides the button.
  final ValueChanged<Word>? onSpeak;
}
