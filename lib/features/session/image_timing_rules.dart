import 'package:rec_po_rec/domain/model/app_settings.dart';

/// «Когда показывать картинку» (`docs/product/dictionary.md`, «Картинка»)
/// for the side shown first: [serbianShown] is the Serbian word, otherwise
/// the translation.
bool showsImageFirst(ImageTiming timing, {required bool serbianShown}) =>
    switch (timing) {
      ImageTiming.immediately => true,
      ImageTiming.withSerbian => serbianShown,
      ImageTiming.withTranslation => !serbianShown,
      ImageTiming.whenExpanded || ImageTiming.never => false,
    };

/// Whether an open card shows the photo.
bool showsImageOpen(ImageTiming timing) => timing != ImageTiming.never;
