import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rec_po_rec/features/settings/font_licenses.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(LicenseRegistry.reset);

  test('registers the OFL licenses of Onest and Lora', () async {
    registerFontLicenses();

    final entries = await LicenseRegistry.licenses.toList();
    for (final family in ['Onest', 'Lora']) {
      final entry = entries.singleWhere(
        (entry) => entry.packages.contains(family),
      );
      final text = entry.paragraphs.map((paragraph) => paragraph.text).join();
      expect(text, contains('SIL Open Font License'), reason: family);
    }
  });
}
