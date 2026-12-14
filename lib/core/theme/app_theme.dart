import 'package:flutter/material.dart';
import 'package:material_color_utilities/material_color_utilities.dart';
import 'package:rec_po_rec/core/theme/backdrop_page_transitions.dart';
import 'package:rec_po_rec/core/theme/wallpaper_palette.dart';
import 'package:rec_po_rec/core/widgets/glass_sheen.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// App themes. The only file where raw colors may be written: everything
/// else takes colors from the theme (see the `no_hardcoded_colors` lint).
///
/// The look follows Liquid Glass adapted to Android (ADR 0005): a warm
/// backdrop with soft plum, apricot and sage light, quiet frosted panels
/// for content and raised glass for the controls that float above it. The
/// accent is plum (šljiva). Interface text is set in Onest; Serbian words
/// in Lora.
///
/// With «Цвета обоев» (ADR 0005, decision 6) the accent, the selected
/// spots and the light of the backdrop come from the wallpaper palette of
/// the phone instead; the colors of grades and word states stay the same.
abstract final class AppTheme {
  /// Plum accent that the whole color scheme is derived from.
  static const _seed = Color(0xFF6B2D5C);

  /// Font family of the interface.
  static const uiFontFamily = 'Onest';

  /// Font family of Serbian words on cards.
  static const serbianFontFamily = 'Lora';

  static ThemeData get light => of(Brightness.light);

  static ThemeData get dark => of(Brightness.dark);

  /// The theme of [brightness]; [wallpaper] replaces the plum when given.
  static ThemeData of(Brightness brightness, {WallpaperPalette? wallpaper}) {
    final isLight = brightness == Brightness.light;
    final (scheme, palette, glass) = wallpaper == null
        ? (
            isLight ? _lightScheme() : _darkScheme(),
            isLight ? AppPalette.light : AppPalette.dark,
            isLight ? GlassStyle.light : GlassStyle.dark,
          )
        : WallpaperColors(wallpaper, brightness).tokens;

    return _build(scheme, palette, glass);
  }

  static ThemeData _build(
    ColorScheme scheme,
    AppPalette palette,
    GlassStyle glass,
  ) {
    final isLight = scheme.brightness == Brightness.light;

    return ThemeData(
      colorScheme: scheme,
      fontFamily: uiFontFamily,
      // Every page paints the backdrop of its own (AppBackdrop), so the
      // scaffolds let it through.
      scaffoldBackgroundColor: const Color(0x00000000),
      canvasColor: scheme.surface,
      extensions: [
        palette,
        glass,
        if (isLight) WordStateColors.light else WordStateColors.dark,
      ],
      textTheme: _textTheme,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {TargetPlatform.android: BackdropPageTransitions()},
      ),
      filledButtonTheme: _filledButtons(palette),
      outlinedButtonTheme: _outlinedButtons(palette),
      textButtonTheme: const TextButtonThemeData(
        style: ButtonStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: palette.accentFill,
        foregroundColor: palette.onAccentFill,
        shape: const StadiumBorder(),
        elevation: 4,
        highlightElevation: 6,
      ),
      segmentedButtonTheme: const SegmentedButtonThemeData(
        style: ButtonStyle(shape: WidgetStatePropertyAll(StadiumBorder())),
      ),
      chipTheme: ChipThemeData(
        shape: StadiumBorder(side: BorderSide(color: palette.outline)),
      ),
      cardTheme: CardThemeData(
        color: glass.panel,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: const RoundedSuperellipseBorder(borderRadius: panelRadius),
      ),
      appBarTheme: _appBar(scheme, glass),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: const Color(0x00000000),
        shape: const RoundedSuperellipseBorder(borderRadius: sheetRadius),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: const Color(0x00000000),
        showDragHandle: true,
        shape: const RoundedSuperellipseBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: StadiumBorder(),
        insetPadding: EdgeInsets.fromLTRB(16, 0, 16, 12),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerLowest,
        surfaceTintColor: const Color(0x00000000),
        shape: const RoundedSuperellipseBorder(borderRadius: panelRadius),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(
            scheme.surfaceContainerLowest,
          ),
          surfaceTintColor: const WidgetStatePropertyAll(Color(0x00000000)),
          shape: const WidgetStatePropertyAll(
            RoundedSuperellipseBorder(borderRadius: panelRadius),
          ),
        ),
      ),
      switchTheme: _switches(scheme, palette),
      dividerTheme: DividerThemeData(color: palette.outline, space: 1),
    );
  }

  /// Corners of a content panel.
  static const panelRadius = BorderRadius.all(Radius.circular(26));

  /// Corners of a dialog and of the swipe card.
  static const sheetRadius = BorderRadius.all(Radius.circular(32));

  /// The one tinted, prominent action of a screen: plum with a glass sheen.
  static FilledButtonThemeData _filledButtons(
    AppPalette palette,
  ) => FilledButtonThemeData(
    style: ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(64, 56)),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) ? null : palette.accentFill,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.disabled) ? null : palette.onAccentFill,
      ),
      backgroundBuilder: GlassSheen.build,
      textStyle: const WidgetStatePropertyAll(
        TextStyle(
          fontFamily: uiFontFamily,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );

  /// Colors of a tonal button, a secondary action: the filled button theme
  /// paints every [FilledButton] in the accent, tonal ones included, so a
  /// tonal button merges this into its style.
  static ButtonStyle tonal(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? null
            : scheme.secondaryContainer,
      ),
      foregroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled)
            ? null
            : scheme.onSecondaryContainer,
      ),
    );
  }

  static OutlinedButtonThemeData _outlinedButtons(AppPalette palette) =>
      OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          side: WidgetStatePropertyAll(BorderSide(color: palette.outline)),
        ),
      );

  /// Bars of the inner screens float on the backdrop: clear at rest, a
  /// frosted edge once the content scrolls under them.
  static AppBarTheme _appBar(ColorScheme scheme, GlassStyle glass) =>
      AppBarTheme(
        backgroundColor: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.scrolledUnder)
              ? glass.bar
              : const Color(0x00000000),
        ),
        surfaceTintColor: const Color(0x00000000),
        scrolledUnderElevation: 0,
        foregroundColor: scheme.onSurface,
        titleTextStyle: TextStyle(
          fontFamily: uiFontFamily,
          fontSize: 19,
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      );

  static SwitchThemeData _switches(ColorScheme scheme, AppPalette palette) =>
      SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? const Color(0xFFFFFFFF)
              : null,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? palette.know
              : palette.fill,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Color(0x00000000)),
      );

  static ColorScheme _lightScheme() {
    final base = ColorScheme.fromSeed(seedColor: _seed);

    return base.copyWith(
      primary: _seed,
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFF3E2EC),
      onPrimaryContainer: const Color(0xFF52203F),
      // Tonal buttons, selected segments and chips: brand plum, not the
      // seed's pink (UX audit, H6).
      secondaryContainer: const Color(0xFFF3E2EC),
      onSecondaryContainer: const Color(0xFF52203F),
      surface: const Color(0xFFF7F1EB),
      onSurface: const Color(0xFF2B1E27),
      onSurfaceVariant: const Color(0xFF6B5A64),
      surfaceContainerLowest: const Color(0xFFFFFFFF),
      surfaceContainerLow: const Color(0xFFF8F1EA),
      surfaceContainer: const Color(0xFFF4EDE5),
      surfaceContainerHigh: const Color(0xFFEFE6DC),
      outline: const Color(0xFFB9A9B2),
      outlineVariant: const Color(0xFFE5D9CC),
      error: const Color(0xFFB3261E),
      errorContainer: const Color(0xFFF9DEDC),
    );
  }

  /// Night plum instead of the seed's generic pink: a deep warm base, a
  /// soft orchid accent for text and icons.
  static ColorScheme _darkScheme() {
    final base = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    );

    return base.copyWith(
      primary: const Color(0xFFE9B4D8),
      onPrimary: const Color(0xFF45173A),
      primaryContainer: const Color(0xFF4E2343),
      onPrimaryContainer: const Color(0xFFF8DCEE),
      secondaryContainer: const Color(0xFF4E2343),
      onSecondaryContainer: const Color(0xFFF8DCEE),
      surface: const Color(0xFF151015),
      onSurface: const Color(0xFFF3E9EF),
      onSurfaceVariant: const Color(0xFFC6B5C0),
      surfaceContainerLowest: const Color(0xFF221A21),
      surfaceContainerLow: const Color(0xFF1C151B),
      surfaceContainer: const Color(0xFF261D25),
      surfaceContainerHigh: const Color(0xFF30252E),
      outline: const Color(0xFF8E7C88),
      outlineVariant: const Color(0xFF3B3038),
    );
  }

  static const _textTheme = TextTheme(
    headlineMedium: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.6,
      height: 1.15,
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
    ),
    titleMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(fontSize: 16, height: 1.5),
    bodyMedium: TextStyle(fontSize: 14, height: 1.45),
    labelLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      letterSpacing: 0.5,
    ),
  );
}

/// Colors outside the Material scheme: swipe meanings, labels, surfaces.
///
/// Read with `Theme.of(context).extension<AppPalette>()!` or
/// `AppPalette.of(context)`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const new({
    required this.know,
    required this.knowContainer,
    required this.dontKnow,
    required this.dontKnowContainer,
    required this.dontKnowOnContainer,
    required this.falseFriend,
    required this.falseFriendContainer,
    required this.surface2,
    required this.outline,
    required this.cardShadow,
    required this.scrim,
    required this.fill,
    required this.accentFill,
    required this.onAccentFill,
  });

  static const light = AppPalette(
    know: Color(0xFF2C6658),
    knowContainer: Color(0xFFDDEEE8),
    dontKnow: Color(0xFFA8501C),
    dontKnowContainer: Color(0xFFF8E3D4),
    dontKnowOnContainer: Color(0xFF8C3F12),
    falseFriend: Color(0xFF7A4B00),
    falseFriendContainer: Color(0xFFFBE9C2),
    // Translucent: the same fill reads on the backdrop and on a panel.
    surface2: Color(0x142B1E27),
    outline: Color(0x1F2B1E27),
    cardShadow: Color(0x1A4A1E3E),
    scrim: Color(0x6B2B1E27),
    fill: Color(0x0F2B1E27),
    accentFill: Color(0xFF6B2D5C),
    onAccentFill: Color(0xFFFFFFFF),
  );

  static const dark = AppPalette(
    know: Color(0xFF8FD3BF),
    knowContainer: Color(0xFF1E3F36),
    dontKnow: Color(0xFFF2B48A),
    dontKnowContainer: Color(0xFF4F2A12),
    dontKnowOnContainer: Color(0xFFF8CBA8),
    falseFriend: Color(0xFFF5C977),
    falseFriendContainer: Color(0xFF4A3300),
    surface2: Color(0x1FFFFFFF),
    outline: Color(0x24FFFFFF),
    cardShadow: Color(0x59000000),
    scrim: Color(0x99000000),
    fill: Color(0x14FFFFFF),
    // White on it is 5.9:1; the orchid `primary` stays for text and icons.
    accentFill: Color(0xFF94407F),
    onAccentFill: Color(0xFFFFFFFF),
  );

  /// Swipe "знаю" (left by default).
  final Color know;
  final Color knowContainer;

  /// Swipe "не знаю" (right by default).
  final Color dontKnow;
  final Color dontKnowContainer;

  /// "Не знаю" text on [dontKnowContainer]: 5.97:1 (plain [dontKnow] is
  /// 4.42:1 there).
  final Color dontKnowOnContainer;

  /// "Ложный друг" label.
  final Color falseFriend;
  final Color falseFriendContainer;

  /// Secondary surface: segmented tabs, placeholders, icon wells. It is
  /// translucent, so it reads the same on the backdrop and on a panel.
  final Color surface2;

  /// Hairline borders of fields, chips and options.
  final Color outline;

  final Color cardShadow;

  /// Dim layer behind dialogs.
  final Color scrim;

  /// Quiet fill of secondary controls, such as the track of a switch.
  final Color fill;

  /// The prominent action: «Начать занятие», «Добавить», «Дальше».
  final Color accentFill;

  /// Text and icons on [accentFill].
  final Color onAccentFill;

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ?? light;

  @override
  AppPalette copyWith({
    Color? know,
    Color? dontKnow,
    Color? accentFill,
    Color? onAccentFill,
  }) {
    return AppPalette(
      know: know ?? this.know,
      knowContainer: knowContainer,
      dontKnow: dontKnow ?? this.dontKnow,
      dontKnowContainer: dontKnowContainer,
      dontKnowOnContainer: dontKnowOnContainer,
      falseFriend: falseFriend,
      falseFriendContainer: falseFriendContainer,
      surface2: surface2,
      outline: outline,
      cardShadow: cardShadow,
      scrim: scrim,
      fill: fill,
      accentFill: accentFill ?? this.accentFill,
      onAccentFill: onAccentFill ?? this.onAccentFill,
    );
  }

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;

    return AppPalette(
      know: Color.lerp(know, other.know, t)!,
      knowContainer: Color.lerp(knowContainer, other.knowContainer, t)!,
      dontKnow: Color.lerp(dontKnow, other.dontKnow, t)!,
      dontKnowContainer: Color.lerp(
        dontKnowContainer,
        other.dontKnowContainer,
        t,
      )!,
      dontKnowOnContainer: Color.lerp(
        dontKnowOnContainer,
        other.dontKnowOnContainer,
        t,
      )!,
      falseFriend: Color.lerp(falseFriend, other.falseFriend, t)!,
      falseFriendContainer: Color.lerp(
        falseFriendContainer,
        other.falseFriendContainer,
        t,
      )!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      outline: Color.lerp(outline, other.outline, t)!,
      cardShadow: Color.lerp(cardShadow, other.cardShadow, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      fill: Color.lerp(fill, other.fill, t)!,
      accentFill: Color.lerp(accentFill, other.accentFill, t)!,
      onAccentFill: Color.lerp(onAccentFill, other.onAccentFill, t)!,
    );
  }
}

/// Colors of the glass layer and of the backdrop it floats on (ADR 0005).
///
/// Glass is for controls that float above content: the tab bar, the bars
/// and buttons of the session, the search field. Content sits on [panel],
/// a quiet frosted surface without blur.
@immutable
class GlassStyle extends ThemeExtension<GlassStyle> {
  const new({
    required this.tint,
    required this.sheen,
    required this.rimLight,
    required this.rimShade,
    required this.shadow,
    required this.lens,
    required this.panel,
    required this.panelRim,
    required this.bar,
    required this.backdrop,
    required this.glows,
  });

  static const light = GlassStyle(
    tint: Color(0x99FFFFFF),
    sheen: Color(0x66FFFFFF),
    rimLight: Color(0xF2FFFFFF),
    rimShade: Color(0x142B1E27),
    shadow: Color(0x244A1E3E),
    lens: Color(0x1A6B2D5C),
    panel: Color(0xC7FFFFFF),
    panelRim: Color(0xB3FFFFFF),
    bar: Color(0xEBF7F1EB),
    backdrop: Color(0xFFF7F1EB),
    glows: [Color(0xFFEBCFE1), Color(0xFFF8DCC6), Color(0xFFD9EAE0)],
  );

  static const dark = GlassStyle(
    tint: Color(0x8C2B222A),
    sheen: Color(0x1FFFFFFF),
    rimLight: Color(0x47FFFFFF),
    rimShade: Color(0x0FFFFFFF),
    shadow: Color(0x73000000),
    lens: Color(0x29E9B4D8),
    panel: Color(0x14FFFFFF),
    panelRim: Color(0x14FFFFFF),
    bar: Color(0xEB151015),
    backdrop: Color(0xFF151015),
    glows: [Color(0xFF4A1F41), Color(0xFF3A2416), Color(0xFF13322D)],
  );

  /// Blur of what is behind the glass, in logical pixels.
  static const double blurSigma = 18;

  /// Color boost of what is behind the glass: light passing through it
  /// picks up the colors under it.
  static const double saturation = 1.7;

  /// Fill of the glass over the blurred backdrop.
  final Color tint;

  /// Light on the upper half of the glass.
  final Color sheen;

  /// Rim where the light comes from: the top left.
  final Color rimLight;

  /// Rim on the far side: the bottom right.
  final Color rimShade;

  /// Soft shadow under a floating control.
  final Color shadow;

  /// The selected spot inside glass: the tab under the finger, the chosen
  /// segment.
  final Color lens;

  /// Content panels: frosted, without blur and without a shadow.
  final Color panel;

  /// Hairline highlight around a [panel].
  final Color panelRim;

  /// A bar with content scrolled under it.
  final Color bar;

  /// Base color of the backdrop.
  final Color backdrop;

  /// Three soft lights of the backdrop: plum at the top, apricot on the
  /// right, sage at the bottom.
  final List<Color> glows;

  static GlassStyle of(BuildContext context) =>
      Theme.of(context).extension<GlassStyle>() ?? light;

  @override
  GlassStyle copyWith({
    Color? tint,
    Color? lens,
    Color? bar,
    Color? backdrop,
    List<Color>? glows,
  }) {
    return GlassStyle(
      tint: tint ?? this.tint,
      sheen: sheen,
      rimLight: rimLight,
      rimShade: rimShade,
      shadow: shadow,
      lens: lens ?? this.lens,
      panel: panel,
      panelRim: panelRim,
      bar: bar ?? this.bar,
      backdrop: backdrop ?? this.backdrop,
      glows: glows ?? this.glows,
    );
  }

  @override
  GlassStyle lerp(GlassStyle? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;

    return GlassStyle(
      tint: mix(tint, other.tint),
      sheen: mix(sheen, other.sheen),
      rimLight: mix(rimLight, other.rimLight),
      rimShade: mix(rimShade, other.rimShade),
      shadow: mix(shadow, other.shadow),
      lens: mix(lens, other.lens),
      panel: mix(panel, other.panel),
      panelRim: mix(panelRim, other.panelRim),
      bar: mix(bar, other.bar),
      backdrop: mix(backdrop, other.backdrop),
      glows: [
        for (final (index, glow) in glows.indexed)
          mix(glow, other.glows[index]),
      ],
    );
  }
}

/// Theme colors taken from the wallpaper palette of the phone (Android 12
/// and newer): «Цвета обоев», ADR 0005, decision 6.
///
/// Only the hue changes. Tones follow the plum theme: a pale base, three
/// soft lights, an accent white text reads on (tone 40, at least 4.5:1).
class WallpaperColors {
  const new(this.wallpaper, this.brightness);

  final WallpaperPalette wallpaper;

  final Brightness brightness;

  bool get _isLight => brightness == Brightness.light;

  /// The accent for text and icons.
  Color get accent => _tone(wallpaper.primary, _isLight ? 40 : 80);

  /// The hues of the palette as the settings show them: accent, tertiary
  /// and secondary.
  List<Color> get swatch {
    final tone = _isLight ? 40 : 80;

    return [
      _tone(wallpaper.primary, tone),
      _tone(wallpaper.tertiary, tone),
      _tone(wallpaper.secondary, tone),
    ];
  }

  /// The three lights of the backdrop: accent, tertiary and secondary hue.
  List<Color> get glows => _isLight
      ? [
          _tone(wallpaper.primary, 88),
          _tone(wallpaper.tertiary, 90),
          _tone(wallpaper.secondary, 92),
        ]
      : [
          _tone(wallpaper.primary, 20),
          _tone(wallpaper.tertiary, 18),
          _tone(wallpaper.secondary, 16),
        ];

  /// Color scheme, palette and glass of the theme.
  (ColorScheme, AppPalette, GlassStyle) get tokens => (
    _scheme(),
    (_isLight ? AppPalette.light : AppPalette.dark).copyWith(
      accentFill: _tone(wallpaper.primary, 40),
      onAccentFill: const Color(0xFFFFFFFF),
    ),
    _glass(),
  );

  ColorScheme _scheme() {
    final seeded = ColorScheme.fromSeed(
      seedColor: _tone(wallpaper.primary, 40),
      brightness: brightness,
    );

    return _withSurfaces(_withAccents(seeded));
  }

  /// The accent roles at the tones of the Material 3 scheme.
  ColorScheme _withAccents(ColorScheme scheme) {
    final WallpaperPalette(:primary, :secondary, :tertiary) = wallpaper;

    return scheme.copyWith(
      primary: accent,
      onPrimary: _pick(primary, 100, 20),
      primaryContainer: _pick(primary, 90, 30),
      onPrimaryContainer: _pick(primary, 10, 90),
      inversePrimary: _pick(primary, 80, 40),
      surfaceTint: accent,
      secondary: _pick(secondary, 40, 80),
      onSecondary: _pick(secondary, 100, 20),
      secondaryContainer: _pick(secondary, 90, 30),
      onSecondaryContainer: _pick(secondary, 10, 90),
      tertiary: _pick(tertiary, 40, 80),
      onTertiary: _pick(tertiary, 100, 20),
      tertiaryContainer: _pick(tertiary, 90, 30),
      onTertiaryContainer: _pick(tertiary, 10, 90),
    );
  }

  /// Surfaces keep the tones of the plum theme, tinted by the wallpaper.
  ColorScheme _withSurfaces(ColorScheme scheme) {
    final WallpaperPalette(:neutral, :neutralVariant) = wallpaper;

    return scheme.copyWith(
      surface: _pick(neutral, 96, 6),
      onSurface: _pick(neutral, 10, 90),
      onSurfaceVariant: _pick(neutralVariant, 30, 80),
      surfaceContainerLowest: _pick(neutral, 100, 12),
      surfaceContainerLow: _pick(neutral, 96, 10),
      surfaceContainer: _pick(neutral, 94, 14),
      surfaceContainerHigh: _pick(neutral, 92, 18),
      outline: _pick(neutralVariant, 50, 60),
      outlineVariant: _pick(neutralVariant, 80, 30),
      inverseSurface: _pick(neutral, 20, 90),
      onInverseSurface: _pick(neutral, 95, 20),
    );
  }

  GlassStyle _glass() {
    final backdrop = _tone(wallpaper.neutral, _isLight ? 96 : 6);
    final base = _isLight ? GlassStyle.light : GlassStyle.dark;

    return base.copyWith(
      tint: _isLight ? null : _tone(wallpaper.neutral, 16).withAlpha(0x8C),
      lens: accent.withAlpha(_isLight ? 0x1A : 0x29),
      bar: backdrop.withAlpha(0xEB),
      backdrop: backdrop,
      glows: glows,
    );
  }

  /// [light] tone of [palette] in the light theme, [dark] in the dark one.
  Color _pick(TonalPalette palette, int light, int dark) =>
      _tone(palette, _isLight ? light : dark);

  static Color _tone(TonalPalette palette, int tone) =>
      Color(palette.get(tone));
}

/// Colors of the word states (Новое, Знакомое, Заучивается, На повторении,
/// Освоено), kept apart from the swipe colors: «Заучивается» is not the
/// orange of «не знаю» (UX audit, D4). Each state pairs a text/icon color
/// with a container; every pair is at least 4.5:1. Show a state with an
/// icon as well, never by color alone.
@immutable
class WordStateColors extends ThemeExtension<WordStateColors> {
  const new({required this.foreground, required this.container});

  static const light = WordStateColors(
    foreground: {
      LearningState.newWord: Color(0xFF6B5A64),
      LearningState.familiar: Color(0xFF4A5A7A),
      LearningState.learning: Color(0xFF6B2D5C),
      LearningState.reviewing: Color(0xFF355E8C),
      LearningState.mastered: Color(0xFF2C6658),
    },
    container: {
      LearningState.newWord: Color(0xFFF4EDE5),
      LearningState.familiar: Color(0xFFE4E9F2),
      LearningState.learning: Color(0xFFF3E2EC),
      LearningState.reviewing: Color(0xFFE1EAF5),
      LearningState.mastered: Color(0xFFDDEEE8),
    },
  );

  static const dark = WordStateColors(
    foreground: {
      LearningState.newWord: Color(0xFFB9A9B2),
      LearningState.familiar: Color(0xFFB4C3E2),
      LearningState.learning: Color(0xFFEBB8D9),
      LearningState.reviewing: Color(0xFF9EC2EA),
      LearningState.mastered: Color(0xFF8FD3BF),
    },
    container: {
      LearningState.newWord: Color(0xFF2A2227),
      LearningState.familiar: Color(0xFF263045),
      LearningState.learning: Color(0xFF452039),
      LearningState.reviewing: Color(0xFF1E3350),
      LearningState.mastered: Color(0xFF1E3F36),
    },
  );

  final Map<LearningState, Color> foreground;

  final Map<LearningState, Color> container;

  static WordStateColors of(BuildContext context) =>
      Theme.of(context).extension<WordStateColors>() ?? light;

  /// Text and icon color of [state].
  Color foregroundOf(LearningState state) => foreground[state]!;

  /// Background of [state] behind its text or icon.
  Color containerOf(LearningState state) => container[state]!;

  @override
  WordStateColors copyWith({
    Map<LearningState, Color>? foreground,
    Map<LearningState, Color>? container,
  }) {
    return WordStateColors(
      foreground: foreground ?? this.foreground,
      container: container ?? this.container,
    );
  }

  @override
  WordStateColors lerp(WordStateColors? other, double t) {
    if (other == null) return this;

    return WordStateColors(
      foreground: _lerpAll(foreground, other.foreground, t),
      container: _lerpAll(container, other.container, t),
    );
  }

  static Map<LearningState, Color> _lerpAll(
    Map<LearningState, Color> from,
    Map<LearningState, Color> to,
    double t,
  ) => {
    for (final state in LearningState.values)
      state: Color.lerp(from[state], to[state], t)!,
  };
}
