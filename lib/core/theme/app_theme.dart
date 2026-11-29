import 'package:flutter/material.dart';
import 'package:rec_po_rec/domain/model/learning.dart';

/// App themes. The only file where raw colors may be written: everything
/// else takes colors from the theme (see the `no_hardcoded_colors` lint).
///
/// Colors follow the design canvas: a warm light background and a plum
/// accent (šljiva). Interface text is set in Onest; Serbian words in Lora.
abstract final class AppTheme {
  /// Plum accent that the whole color scheme is derived from.
  static const _seed = Color(0xFF6B2D5C);

  /// Font family of the interface.
  static const uiFontFamily = 'Onest';

  /// Font family of Serbian words on cards.
  static const serbianFontFamily = 'Lora';

  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final palette = isLight ? AppPalette.light : AppPalette.dark;
    final scheme = _scheme(brightness);

    return ThemeData(
      colorScheme: scheme,
      fontFamily: uiFontFamily,
      scaffoldBackgroundColor: scheme.surface,
      extensions: [
        palette,
        if (isLight) WordStateColors.light else WordStateColors.dark,
      ],
      textTheme: _textTheme,
      filledButtonTheme: const FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: WidgetStatePropertyAll(Size(64, 56)),
          textStyle: WidgetStatePropertyAll(
            TextStyle(
              fontFamily: uiFontFamily,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(64, 48)),
          side: WidgetStatePropertyAll(BorderSide(color: palette.outline)),
        ),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLowest,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surface2,
        indicatorColor: scheme.primaryContainer,
        height: 80,
      ),
      dividerTheme: DividerThemeData(color: palette.outline, space: 1),
    );
  }

  static ColorScheme _scheme(Brightness brightness) {
    final base = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness);
    if (brightness == Brightness.dark) return base;

    return base.copyWith(
      primary: _seed,
      onPrimary: const Color(0xFFFFFFFF),
      primaryContainer: const Color(0xFFF3E2EC),
      onPrimaryContainer: const Color(0xFF52203F),
      // Tonal buttons, selected segments and chips: brand plum, not the
      // seed's pink (UX audit, H6).
      secondaryContainer: const Color(0xFFF3E2EC),
      onSecondaryContainer: const Color(0xFF52203F),
      surface: const Color(0xFFFBF6F0),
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

  static const _textTheme = TextTheme(
    headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
    titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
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
  });

  static const light = AppPalette(
    know: Color(0xFF2C6658),
    knowContainer: Color(0xFFDDEEE8),
    dontKnow: Color(0xFFA8501C),
    dontKnowContainer: Color(0xFFF8E3D4),
    dontKnowOnContainer: Color(0xFF8C3F12),
    falseFriend: Color(0xFF7A4B00),
    falseFriendContainer: Color(0xFFFBE9C2),
    surface2: Color(0xFFF4EDE5),
    outline: Color(0xFFE5D9CC),
    cardShadow: Color(0x142B1E27),
    scrim: Color(0x852B1E27),
  );

  static const dark = AppPalette(
    know: Color(0xFF8FD3BF),
    knowContainer: Color(0xFF1E3F36),
    dontKnow: Color(0xFFF2B48A),
    dontKnowContainer: Color(0xFF4F2A12),
    dontKnowOnContainer: Color(0xFFF8CBA8),
    falseFriend: Color(0xFFF5C977),
    falseFriendContainer: Color(0xFF4A3300),
    surface2: Color(0xFF2A2227),
    outline: Color(0xFF4A3D45),
    cardShadow: Color(0x40000000),
    scrim: Color(0xAA000000),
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

  /// Secondary surface: navigation bar, segmented tabs, placeholders.
  final Color surface2;

  /// Hairline borders of fields, chips and options.
  final Color outline;

  final Color cardShadow;

  /// Dim layer behind dialogs.
  final Color scrim;

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ?? light;

  @override
  AppPalette copyWith({Color? know, Color? dontKnow}) {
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
    );
  }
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
