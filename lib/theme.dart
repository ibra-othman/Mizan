import 'package:flutter/material.dart';

/// Design tokens ported from the HTML/CSS deliverable (css/app.css).
///
/// Every colour here is theme-aware: the app has a light and a dark look, and
/// flipping [Mz.dark] switches all of them together. Colours written as plain
/// literals inside the screens go through [Mz.c] so they follow the same
/// switch (see the comment on [c]).
class Mz {
  /// True while the app is showing the dark look. `main.dart` sets this from
  /// the saved setting before it builds the widget tree.
  static bool dark = false;

  // ---------------------------------------------------------------- brand
  // Fixed brand colours: the navy panels and the gold logo keep their exact
  // values in both themes, so the identity never shifts.
  static const navy900 = Color(0xFF071633);
  static const navy800 = Color(0xFF0A1B3F);
  static const navy700 = Color(0xFF0E2A5A);
  static const navy600 = Color(0xFF16376E);

  // ---------------------------------------------------------------- tokens
  static Color get page => dark ? const Color(0xFF0B1220) : const Color(0xFFF4F7FD);

  /// Card / panel surface.
  static Color get surface => dark ? const Color(0xFF151E30) : const Color(0xFFFFFFFF);

  /// Slightly recessed surface used inside panels and in form fields.
  static Color get surfaceAlt => dark ? const Color(0xFF1A2436) : const Color(0xFFFAFBFE);

  /// Kept for the old `Panel(color: Mz.white)` call sites.
  static Color get white => surface;

  static Color get ink => dark ? const Color(0xFFE9EFFA) : const Color(0xFF0F1B33);
  static Color get ink2 => dark ? const Color(0xFFC4D0E4) : const Color(0xFF2A3A57);
  static Color get muted => dark ? const Color(0xFF94A3BD) : const Color(0xFF6B7A93);
  static Color get muted2 => dark ? const Color(0xFF7D8BA5) : const Color(0xFF8C99AF);
  static Color get line => dark ? const Color(0xFF27344C) : const Color(0xFFE6EAF3);

  /// Navy used as text or icon on a light surface (links, headers, icons).
  static Color get acc => dark ? const Color(0xFFA8C3F1) : navy700;
  static Color get accStrong => dark ? const Color(0xFFD4E2F9) : navy800;

  static Color get mintBg => dark ? const Color(0xFF14291F) : const Color(0xFFE9F6EE);
  static Color get mintLine => dark ? const Color(0xFF1F4634) : const Color(0xFFCDE9D9);
  static Color get green => dark ? const Color(0xFF6FCF97) : const Color(0xFF2E8B57);
  static Color get green2 => const Color(0xFF57BE8A);
  static Color get creamBg => dark ? const Color(0xFF2A2214) : const Color(0xFFFCF1E0);
  static Color get creamLine => dark ? const Color(0xFF47391B) : const Color(0xFFF6E0C2);
  static Color get amber => dark ? const Color(0xFFE7B96B) : const Color(0xFFB8802A);
  static const amber2 = Color(0xFFF2B455);
  static Color get blue => dark ? const Color(0xFF6C9BE0) : const Color(0xFF3F72BE);
  static Color get blue2 => const Color(0xFF6B95D6);
  static Color get red => dark ? const Color(0xFFE58C82) : const Color(0xFFB4544A);
  static Color get softBlue => dark ? const Color(0xFF1C2942) : const Color(0xFFE9EFFB);

  static const radiusLg = 20.0;
  static const radiusMd = 14.0;
  static const radiusSm = 10.0;

  static const sidebarWidth = 236.0;
  static const railWidth = 78.0;

  static List<BoxShadow> get shadow => dark
      ? const [BoxShadow(color: Color(0x59000000), blurRadius: 30, offset: Offset(0, 10))]
      : const [BoxShadow(color: Color(0x120F1B33), blurRadius: 30, offset: Offset(0, 10))];
  static List<BoxShadow> get shadowSm => dark
      ? const [BoxShadow(color: Color(0x40000000), blurRadius: 14, offset: Offset(0, 4))]
      : const [BoxShadow(color: Color(0x0D0F1B33), blurRadius: 14, offset: Offset(0, 4))];

  static const sidebarGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF0C2150), Color(0xFF081633), Color(0xFF07122B)],
    stops: [0.0, 0.55, 1.0],
  );

  static ThemeData theme() {
    final base = ThemeData(
      useMaterial3: true,
      fontFamily: 'Cairo',
      brightness: dark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: page,
      colorScheme: ColorScheme.fromSeed(
        seedColor: navy800,
        brightness: dark ? Brightness.dark : Brightness.light,
        primary: dark ? const Color(0xFF24406F) : navy800,
        surface: surface,
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: ink,
        displayColor: ink,
        fontFamily: 'Cairo',
      ),
      dividerColor: line,
      dialogTheme: DialogThemeData(backgroundColor: surface),
      bottomSheetTheme: BottomSheetThemeData(backgroundColor: page),
      canvasColor: surface,
    );
  }

  // ------------------------------------------------------- literal colours
  /// Maps a colour that was written as a fixed literal in a screen to the
  /// matching colour of the current theme. In the light theme it returns the
  /// value untouched; in the dark theme it returns the hand-picked equivalent
  /// from [_darkOverrides], or a computed one that keeps the hue and flips the
  /// lightness for anything not listed there.
  static Color c(Color light) {
    if (!dark) return light;
    final hit = _darkOverrides[light.toARGB32()];
    if (hit != null) return hit;
    return _auto(light);
  }

  static Color _auto(Color light) {
    final hsl = HSLColor.fromColor(light);
    final l = hsl.lightness;
    final s = hsl.saturation;
    if (l >= 0.86) {
      // A light tint used as a surface: keep the hue, drop it to a dark plate.
      return HSLColor.fromAHSL(light.a, hsl.hue, (s * 0.55).clamp(0.0, 1.0),
              (0.09 + (1 - l) * 0.7).clamp(0.07, 0.20))
          .toColor();
    }
    if (l >= 0.62) {
      // A light border / track.
      return HSLColor.fromAHSL(light.a, hsl.hue, (s * 0.6).clamp(0.0, 1.0), 0.24).toColor();
    }
    if (l >= 0.34) {
      // A muted text tint.
      return HSLColor.fromAHSL(light.a, hsl.hue, (s * 0.85).clamp(0.0, 1.0), 0.68).toColor();
    }
    // A dark text tint.
    return HSLColor.fromAHSL(light.a, hsl.hue, (s * 0.9).clamp(0.0, 1.0), 0.80).toColor();
  }

  /// Light literal -> dark equivalent, for the colours the screens use most.
  static const Map<int, Color> _darkOverrides = <int, Color>{
    // ---- light neutral surfaces
    0xFFFAFBFE: Color(0xFF1A2436),
    0xFFF7F9FD: Color(0xFF1A2436),
    0xFFF7F9FE: Color(0xFF1A2436),
    0xFFF6F9FF: Color(0xFF1A2436),
    0xFFF4F7FD: Color(0xFF111A29),
    0xFFF3F8F5: Color(0xFF15261E),
    0xFFF1F5FD: Color(0xFF1A2436),
    0xFFF1F4FA: Color(0xFF1A2436),
    0xFFF0F8F3: Color(0xFF15261E),
    0xFFEDF3FE: Color(0xFF1A2436),
    0xFFEDF3FD: Color(0xFF1A2436),
    0xFFEDF1F8: Color(0xFF22304A),
    0xFFEEF2F9: Color(0xFF212C42),
    0xFFE9EEF7: Color(0xFF212C42),
    0xFFEAEEF6: Color(0xFF27344C),
    // ---- borders
    0xFFE6EAF3: Color(0xFF27344C),
    0xFFDDE5F2: Color(0xFF2C3A55),
    0xFFDCE6F7: Color(0xFF2C3A55),
    0xFFDCE3F0: Color(0xFF2C3A55),
    0xFFD5DEEE: Color(0xFF2C3A55),
    0xFFCFDCF4: Color(0xFF2C3A55),
    0xFFBFD3EE: Color(0xFF2C3A55),
    0xFFB3C0D4: Color(0xFF3A4863),
    0xFFC9D8F2: Color(0xFF3B5486),
    // ---- mint / green tints
    0xFFE9F6EE: Color(0xFF14291F),
    0xFFEAF7EE: Color(0xFF14291F),
    0xFFEAF6EE: Color(0xFF14291F),
    0xFFDCF1E4: Color(0xFF1B3B2B),
    0xFFD9F0E2: Color(0xFF1B3B2B),
    0xFFD6EBDD: Color(0xFF1B3B2B),
    0xFFCBEBD8: Color(0xFF245039),
    0xFFC9E7D4: Color(0xFF245039),
    0xFFC4E4D2: Color(0xFF245039),
    0xFFCDE9D9: Color(0xFF1F4634),
    // ---- cream / gold tints (text-side golds only; the logo golds below
    //      are pinned so the identity keeps its colour)
    0xFFFCF1E0: Color(0xFF2A2214),
    0xFFFFF7E8: Color(0xFF2A2214),
    0xFFFDF0DC: Color(0xFF2A2214),
    0xFFF3E3C6: Color(0xFF3A2E1A),
    0xFFF6E0C2: Color(0xFF47391B),
    // ---- blue tints
    0xFFE9EFFB: Color(0xFF1C2942),
    // ---- dark text tints, lifted so they read on a dark plate
    0xFF0F1B33: Color(0xFFE9EFFA),
    0xFF2A3A57: Color(0xFFC4D0E4),
    0xFF33415C: Color(0xFFC4D0E4),
    0xFF16233D: Color(0xFFC4D0E4),
    0xFF6B7A93: Color(0xFF94A3BD),
    0xFF8C99AF: Color(0xFF7D8BA5),
    0xFF5A6880: Color(0xFFA9B8CE),
    0xFF6C82A8: Color(0xFFA9B8CE),
    0xFF7E8CA3: Color(0xFFA9B8CE),
    0xFF93A1B7: Color(0xFFA9B8CE),
    0xFF9AA7BC: Color(0xFFA9B8CE),
    0xFF6A5220: Color(0xFFE2C68F),
    0xFF8C6420: Color(0xFFE2C68F),
    0xFF7A5F28: Color(0xFFE2C68F),
    0xFF3F6E56: Color(0xFF8FD3AE),
    0xFF2C6B4C: Color(0xFF8FD3AE),
    0xFF4E7A63: Color(0xFF8FD3AE),
    0xFF1E4A34: Color(0xFF8FD3AE),
    0xFF3C7A5B: Color(0xFF8FD3AE),
    // ---- pinned: the gold logo, the navy art panels and the sidebar greens
    0xFFFBEBC4: Color(0xFFFBEBC4),
    0xFFE7C583: Color(0xFFE7C583),
    0xFFCFA65C: Color(0xFFCFA65C),
    0xFFA9803A: Color(0xFFA9803A),
    0xFFFFF6DD: Color(0xFFFFF6DD),
    0xFFEBCE95: Color(0xFFEBCE95),
    0xFFC9A05A: Color(0xFFC9A05A),
    0xFFD8B368: Color(0xFFD8B368),
    0xFFD9C79B: Color(0xFFD9C79B),
    0xFFA9BAD6: Color(0xFFA9BAD6),
    0xFF8FA6CC: Color(0xFF8FA6CC),
    0xFF93A6C6: Color(0xFF93A6C6),
    0xFF9FB2D1: Color(0xFF9FB2D1),
    0xFF0C2454: Color(0xFF0C2454),
    0xFF081633: Color(0xFF081633),
    0xFF07122B: Color(0xFF07122B),
    0xFF0C2150: Color(0xFF0C2150),
    0xFF0A1B3F: Color(0xFF0A1B3F),
    0xFF06122B: Color(0xFF06122B),
    0xFF12305F: Color(0xFF12305F),
    0xFF0E2549: Color(0xFF0E2549),
    0xFF122E63: Color(0xFF122E63),
    0xFF132E63: Color(0xFF132E63),
    0xFF16376E: Color(0xFF16376E),
    0xFF1B3A73: Color(0xFF1B3A73),
    0xFF1E3E78: Color(0xFF1E3E78),
    0xFF4C7AC4: Color(0xFF4C7AC4),
  };
}

/// Base text style helper. The colour defaults to the theme's main ink, so a
/// style written for the light theme still reads in the dark one.
TextStyle mzt({
  double size = 12.5,
  FontWeight weight = FontWeight.w600,
  Color? color,
  double? height,
  double? letterSpacing,
  String family = 'Cairo',
}) =>
    TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: weight,
      color: color ?? Mz.ink,
      height: height,
      letterSpacing: letterSpacing,
    );

TextStyle kufi({
  double size = 25,
  FontWeight weight = FontWeight.w700,
  Color? color,
  double? letterSpacing,
}) =>
    TextStyle(
      fontFamily: 'Kufi',
      fontSize: size,
      fontWeight: weight,
      color: color ?? Colors.white,
      letterSpacing: letterSpacing,
      height: 1.2,
    );
