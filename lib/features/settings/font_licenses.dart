import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Font families with the asset of their SIL Open Font License.
const _fontLicenses = [
  ('Onest', 'assets/fonts/OFL-Onest.txt'),
  ('Lora', 'assets/fonts/OFL-Lora.txt'),
];

/// Adds the licenses of the bundled fonts to [LicenseRegistry], so the
/// «Лицензии» page lists them. Call once, from `main`.
void registerFontLicenses() => LicenseRegistry.addLicense(_fontLicenseEntries);

Stream<LicenseEntry> _fontLicenseEntries() async* {
  for (final (family, asset) in _fontLicenses) {
    final text = await rootBundle.loadString(asset);
    yield LicenseEntryWithLineBreaks([family], text);
  }
}
