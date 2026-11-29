import 'package:rec_po_rec/domain/model/app_settings.dart';
import 'package:rec_po_rec/domain/script/transliterator.dart';

/// Serbian [latin] text in one line of the chosen [script]: Cyrillic for
/// [ScriptMode.cyrillicOnly], Latin otherwise.
String inScript(String latin, ScriptMode script) =>
    script == ScriptMode.cyrillicOnly
    ? Transliterator.toCyrillic(latin)
    : latin;
