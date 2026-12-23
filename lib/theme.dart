import 'package:flutter/material.dart';
import 'ui/tile_view.dart';

enum DesignDirection { felt, amber, club, light, bold }

/// How the playing surface is painted.
enum TableTexture { felt, wood, marble, gradient, plain }

class DesignPalette {
  const DesignPalette({
    required this.ink,
    required this.bg,
    required this.surface,
    required this.surfaceHigh,
    required this.line,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accentDeep,
    required this.tile,
    required this.tileEdge,
    required this.pip,
    required this.table,
    required this.tableEnd,
    required this.good,
    required this.bgGradient,
    required this.displayFont,
    required this.displayFontLatin,
    required this.bodyFont,
    required this.latinFont,
    required this.radius,
    required this.titleWeight,
  });

  final Color ink;
  final Color bg;
  final Color surface;
  final Color surfaceHigh;
  final Color line;
  final Color text;
  final Color muted;
  final Color accent;
  final Color accentDeep;
  final Color tile;
  final Color tileEdge;
  final Color pip;
  final Color table;
  final Color tableEnd;
  final Color good;
  final List<Color> bgGradient;
  final String displayFont;
  final String displayFontLatin;
  final String bodyFont;
  final String latinFont;
  final double radius;
  final FontWeight titleWeight;
}


/// 0 - green felt: the direction he picked from his reference screenshot.
/// Bright felt table, plain white tiles with crisp black pips, gold accent.
const feltPalette = DesignPalette(
  ink: Color(0xFF10230C),
  bg: Color(0xFF5E9C1E),
  surface: Color(0x33000000),
  surfaceHigh: Color(0x33FFFFFF),
  line: Color(0x33FFFFFF),
  text: Color(0xFFFFFFFF),
  muted: Color(0xFFCFE6C4),
  accent: Color(0xFFFFC531),
  accentDeep: Color(0xFFE0A616),
  tile: Color(0xFFF3EEEB),
  tileEdge: Color(0xFFDAD3CE),
  pip: Color(0xFF101010),
  table: Color(0xFF66A421),
  tableEnd: Color(0xFF5A951A),
  good: Color(0xFF8BE07A),
  bgGradient: [Color(0xFF65A320), Color(0xFF4E8A16)],
  displayFont: 'Cairo',
  displayFontLatin: 'Inter',
  bodyFont: 'Cairo',
  latinFont: 'Inter',
  radius: 16,
  titleWeight: FontWeight.w800,
);

/// 1 - warm club: deep green felt, cream and gold, serif titles.
const clubPalette = DesignPalette(
  ink: Color(0xFF08130F),
  bg: Color(0xFF0E2A22),
  surface: Color(0xFF143529),
  surfaceHigh: Color(0xFF1B4234),
  line: Color(0xFF25523F),
  text: Color(0xFFF6F0E2),
  muted: Color(0xFFA9BFAF),
  accent: Color(0xFFD9A441),
  accentDeep: Color(0xFFB7842A),
  tile: Color(0xFFF8F1DE),
  tileEdge: Color(0xFFE1D4B6),
  pip: Color(0xFF14231C),
  table: Color(0xFF123A2C),
  tableEnd: Color(0xFF0A241C),
  good: Color(0xFF7FD1A0),
  bgGradient: [Color(0xFF17392E), Color(0xFF0C241D)],
  displayFont: 'Amiri',
  displayFontLatin: 'Playfair',
  bodyFont: 'Cairo',
  latinFont: 'Playfair',
  radius: 20,
  titleWeight: FontWeight.w700,
);

/// 2 - bright paper: off-white, charcoal ink, one accent, very clean.
const lightPalette = DesignPalette(
  ink: Color(0xFFFFFFFF),
  bg: Color(0xFFF6F5F1),
  surface: Color(0xFFFFFFFF),
  surfaceHigh: Color(0xFFEFEEE8),
  line: Color(0xFFE3E1D9),
  text: Color(0xFF16181C),
  muted: Color(0xFF6C7178),
  accent: Color(0xFFE2543A),
  accentDeep: Color(0xFFC2432C),
  tile: Color(0xFFFFFFFF),
  tileEdge: Color(0xFFD9D6CC),
  pip: Color(0xFF16181C),
  table: Color(0xFFF1EFE7),
  tableEnd: Color(0xFFE4E1D6),
  good: Color(0xFF2F9E6B),
  bgGradient: [Color(0xFFFFFFFF), Color(0xFFF1EFE9)],
  displayFont: 'Cairo',
  displayFontLatin: 'Inter',
  bodyFont: 'Cairo',
  latinFont: 'Inter',
  radius: 14,
  titleWeight: FontWeight.w800,
);

/// 3 - bold gradient: navy to violet, glassy cards, vivid accent.
const boldPalette = DesignPalette(
  ink: Color(0xFF0B1030),
  bg: Color(0xFF0B1030),
  surface: Color(0xFF1A1F4A),
  surfaceHigh: Color(0xFF242A5C),
  line: Color(0xFF323A78),
  text: Color(0xFFF4F5FF),
  muted: Color(0xFFA8AEDC),
  accent: Color(0xFF7C5CFF),
  accentDeep: Color(0xFF5B3BE0),
  tile: Color(0xFFF7F5FF),
  tileEdge: Color(0xFFD8D2FF),
  pip: Color(0xFF1B1150),
  table: Color(0xFF1A1F55),
  tableEnd: Color(0xFF0C1030),
  good: Color(0xFF3DE0B0),
  bgGradient: [Color(0xFF2A1B63), Color(0xFF0A0F2E)],
  displayFont: 'Cairo',
  displayFontLatin: 'Inter',
  bodyFont: 'Cairo',
  latinFont: 'Inter',
  radius: 26,
  titleWeight: FontWeight.w800,
);

/// The look that is live today: near-black, ivory tiles, amber accent.
const amberPalette = DesignPalette(
  ink: Color(0xFF080A0D),
  bg: Color(0xFF0B0E12),
  surface: Color(0xFF141920),
  surfaceHigh: Color(0xFF1B222B),
  line: Color(0xFF232B35),
  text: Color(0xFFF2F4F7),
  muted: Color(0xFF8C97A6),
  accent: Color(0xFFFFC24B),
  accentDeep: Color(0xFFE9A62B),
  tile: Color(0xFFF7F2E7),
  tileEdge: Color(0xFFDED6C4),
  pip: Color(0xFF15191F),
  table: Color(0xFF0E1512),
  tableEnd: Color(0xFF0A100D),
  good: Color(0xFF39D98A),
  bgGradient: [Color(0xFF161C25), Color(0xFF0B0E12)],
  displayFont: 'Cairo',
  displayFontLatin: 'Inter',
  bodyFont: 'Cairo',
  latinFont: 'Inter',
  radius: 20,
  titleWeight: FontWeight.w700,
);

const Map<DesignDirection, DesignPalette> kPalettes = {
  DesignDirection.felt: feltPalette,
  DesignDirection.amber: amberPalette,
  DesignDirection.club: clubPalette,
  DesignDirection.light: lightPalette,
  DesignDirection.bold: boldPalette,
};

class AppFonts {
  static String display = 'Cairo';
  static String body = 'Cairo';
  static String latin = 'Inter';
}

DesignPalette kCurrentPalette = amberPalette;

class AppColors {
  static Color ink = amberPalette.ink;
  static Color bg = amberPalette.bg;
  static Color surface = amberPalette.surface;
  static Color surfaceHigh = amberPalette.surfaceHigh;
  static Color line = amberPalette.line;
  static Color text = amberPalette.text;
  static Color muted = amberPalette.muted;
  static Color accent = amberPalette.accent;
  static Color accentDeep = amberPalette.accentDeep;
  static Color tile = amberPalette.tile;
  static Color tileEdge = amberPalette.tileEdge;
  static Color pip = amberPalette.pip;
  static Color table = amberPalette.table;
  static Color tableEnd = amberPalette.tableEnd;
  static Color good = amberPalette.good;
  static List<Color> bgGradient = amberPalette.bgGradient;
  static double radius = amberPalette.radius;
  static TileSkin tileSkin = TileSkins.felt;
  static TableTexture texture = TableTexture.plain;
  static String displayLatin = amberPalette.displayFontLatin;
  static FontWeight titleWeight = amberPalette.titleWeight;

  static void applyPalette(DesignPalette p, {TableTexture texture = TableTexture.felt}) {
    kCurrentPalette = p;
    ink = p.ink;
    bg = p.bg;
    surface = p.surface;
    surfaceHigh = p.surfaceHigh;
    line = p.line;
    text = p.text;
    muted = p.muted;
    accent = p.accent;
    accentDeep = p.accentDeep;
    tile = p.tile;
    tileEdge = p.tileEdge;
    pip = p.pip;
    table = p.table;
    tableEnd = p.tableEnd;
    good = p.good;
    bgGradient = p.bgGradient;
    radius = p.radius;
    tileSkin = TileSkins.felt;
    AppColors.texture = texture;
    titleWeight = p.titleWeight;
    AppFonts.display = p.displayFont;
    displayLatin = p.displayFontLatin;
    AppFonts.body = p.bodyFont;
    AppFonts.latin = p.latinFont;
  }

  static void apply(DesignDirection direction) {
    final p = kPalettes[direction]!;
    final texture = switch (direction) {
      DesignDirection.club => TableTexture.felt,
      DesignDirection.bold => TableTexture.gradient,
      _ => TableTexture.felt,
    };
    applyPalette(p, texture: texture);
    if (direction == DesignDirection.amber) tileSkin = TileSkins.classic;
    if (direction == DesignDirection.club) tileSkin = TileSkins.club;
    if (direction == DesignDirection.light) tileSkin = TileSkins.light;
    if (direction == DesignDirection.bold) tileSkin = TileSkins.bold;
  }
}

ThemeData buildTheme(String lang) {
  AppFonts.display = lang == 'ar' ? kCurrentPalette.displayFont : kCurrentPalette.displayFontLatin;
  final base = ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: AppColors.accent,
      secondary: AppColors.good,
      surface: AppColors.surface,
      onPrimary: AppColors.ink,
      brightness: AppColors.bg.computeLuminance() > 0.5 ? Brightness.light : Brightness.dark,
    ),
    textTheme: base.textTheme.apply(fontFamily: AppFonts.body, bodyColor: AppColors.text, displayColor: AppColors.text),
  );
}

TextStyle titleStyle(double size, {FontWeight? weight, Color? color}) => TextStyle(
      fontFamily: AppFonts.display,
      fontSize: size,
      fontWeight: weight ?? AppColors.titleWeight,
      color: color ?? AppColors.text,
      height: 1.2,
      letterSpacing: -0.2,
    );

TextStyle latinStyle(double size, {FontWeight weight = FontWeight.w700, Color? color, double spacing = 0}) => TextStyle(
      fontFamily: AppFonts.latin,
      fontSize: size,
      fontWeight: weight,
      color: color ?? AppColors.text,
      letterSpacing: spacing,
    );
