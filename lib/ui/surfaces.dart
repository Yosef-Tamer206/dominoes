import 'package:flutter/material.dart';
import '../theme.dart';

/// A table surface option: its palette plus how the table itself is painted.
class SurfaceStyle {
  const SurfaceStyle({
    required this.number,
    required this.nameAr,
    required this.nameEn,
    required this.palette,
    required this.texture,
    required this.backdrop,
    required this.backdropInk,
  });

  final int number;
  final String nameAr;
  final String nameEn;
  final DesignPalette palette;
  final TableTexture texture;
  final Color backdrop;
  final Color backdropInk;
}

const greenFelt = SurfaceStyle(
  number: 1,
  nameAr: 'جوخ أخضر',
  nameEn: 'Green felt',
  palette: feltPalette,
  texture: TableTexture.felt,
  backdrop: Color(0xFF1E4A16),
  backdropInk: Color(0xFFFFFFFF),
);

const slateFelt = SurfaceStyle(
  number: 2,
  nameAr: 'جوخ فحمي',
  nameEn: 'Charcoal slate',
  palette: DesignPalette(
    ink: Color(0xFF14171A),
    bg: Color(0xFF17191C),
    surface: Color(0x1AFFFFFF),
    surfaceHigh: Color(0x24FFFFFF),
    line: Color(0x26FFFFFF),
    text: Color(0xFFF2F4F6),
    muted: Color(0xFFA6ADB4),
    accent: Color(0xFFFFC531),
    accentDeep: Color(0xFFE0A616),
    tile: Color(0xFFFFFFFF),
    tileEdge: Color(0xFFD9D9D9),
    pip: Color(0xFF101010),
    table: Color(0xFF2E3237),
    tableEnd: Color(0xFF23262A),
    good: Color(0xFF8BE07A),
    bgGradient: [Color(0xFF1F2226), Color(0xFF101215)],
    displayFont: 'Cairo',
    displayFontLatin: 'Inter',
    bodyFont: 'Cairo',
    latinFont: 'Inter',
    radius: 16,
    titleWeight: FontWeight.w800,
  ),
  texture: TableTexture.felt,
  backdrop: Color(0xFF0D0F11),
  backdropInk: Color(0xFFFFFFFF),
);

const navyTable = SurfaceStyle(
  number: 3,
  nameAr: 'أزرق كحلي',
  nameEn: 'Deep navy',
  palette: DesignPalette(
    ink: Color(0xFF08111F),
    bg: Color(0xFF0C1626),
    surface: Color(0x1FFFFFFF),
    surfaceHigh: Color(0x29FFFFFF),
    line: Color(0x2EFFFFFF),
    text: Color(0xFFEAF1FA),
    muted: Color(0xFF9FB0C6),
    accent: Color(0xFF5AA9FF),
    accentDeep: Color(0xFF3B87D6),
    tile: Color(0xFFFFFFFF),
    tileEdge: Color(0xFFD9D9D9),
    pip: Color(0xFF101010),
    table: Color(0xFF1D3050),
    tableEnd: Color(0xFF13223A),
    good: Color(0xFF8BE07A),
    bgGradient: [Color(0xFF132238), Color(0xFF080F1B)],
    displayFont: 'Cairo',
    displayFontLatin: 'Inter',
    bodyFont: 'Cairo',
    latinFont: 'Inter',
    radius: 16,
    titleWeight: FontWeight.w800,
  ),
  texture: TableTexture.felt,
  backdrop: Color(0xFF060B14),
  backdropInk: Color(0xFFFFFFFF),
);

const woodTable = SurfaceStyle(
  number: 4,
  nameAr: 'خشب دافي',
  nameEn: 'Warm wood',
  palette: DesignPalette(
    ink: Color(0xFF2A1708),
    bg: Color(0xFF3A2416),
    surface: Color(0x33000000),
    surfaceHigh: Color(0x2EFFFFFF),
    line: Color(0x33FFFFFF),
    text: Color(0xFFFFF3E4),
    muted: Color(0xFFE0C3A6),
    accent: Color(0xFFF3B14E),
    accentDeep: Color(0xFFD4913A),
    tile: Color(0xFFFFFFFF),
    tileEdge: Color(0xFFD9D9D9),
    pip: Color(0xFF101010),
    table: Color(0xFF8B5B34),
    tableEnd: Color(0xFF67401F),
    good: Color(0xFF9BD77A),
    bgGradient: [Color(0xFF4A2E1C), Color(0xFF281709)],
    displayFont: 'Cairo',
    displayFontLatin: 'Inter',
    bodyFont: 'Cairo',
    latinFont: 'Inter',
    radius: 16,
    titleWeight: FontWeight.w800,
  ),
  texture: TableTexture.wood,
  backdrop: Color(0xFF1E1109),
  backdropInk: Color(0xFFFFF3E4),
);

const paperTable = SurfaceStyle(
  number: 5,
  nameAr: 'ورق فاتح',
  nameEn: 'Light marble',
  palette: DesignPalette(
    ink: Color(0xFFFFFFFF),
    bg: Color(0xFFF1EFE8),
    surface: Color(0xFFFFFFFF),
    surfaceHigh: Color(0xFFEFEEE8),
    line: Color(0xFFE1DFD6),
    text: Color(0xFF1A1C1F),
    muted: Color(0xFF5E6369),
    accent: Color(0xFF1F7A3D),
    accentDeep: Color(0xFF17602F),
    tile: Color(0xFFFFFFFF),
    tileEdge: Color(0xFFD9D9D9),
    pip: Color(0xFF101010),
    table: Color(0xFFFBFAF6),
    tableEnd: Color(0xFFEDEBE2),
    good: Color(0xFF1F7A3D),
    bgGradient: [Color(0xFFF7F5F0), Color(0xFFE7E4DB)],
    displayFont: 'Cairo',
    displayFontLatin: 'Inter',
    bodyFont: 'Cairo',
    latinFont: 'Inter',
    radius: 16,
    titleWeight: FontWeight.w800,
  ),
  texture: TableTexture.marble,
  backdrop: Color(0xFFDDDAD0),
  backdropInk: Color(0xFF1A1C1F),
);

const gradientTable = SurfaceStyle(
  number: 6,
  nameAr: 'تدرّج جسور',
  nameEn: 'Bold gradient',
  palette: DesignPalette(
    ink: Color(0xFF1A0F2B),
    bg: Color(0xFF1B1030),
    surface: Color(0x2EFFFFFF),
    surfaceHigh: Color(0x38FFFFFF),
    line: Color(0x38FFFFFF),
    text: Color(0xFFF6F1FF),
    muted: Color(0xFFC9BCE8),
    accent: Color(0xFFFFD166),
    accentDeep: Color(0xFFE8B44C),
    tile: Color(0xFFFFFFFF),
    tileEdge: Color(0xFFD9D9D9),
    pip: Color(0xFF101010),
    table: Color(0xFF7A3BF0),
    tableEnd: Color(0xFFD8418C),
    good: Color(0xFF8BE07A),
    bgGradient: [Color(0xFF2B1A55), Color(0xFF120B22)],
    displayFont: 'Cairo',
    displayFontLatin: 'Inter',
    bodyFont: 'Cairo',
    latinFont: 'Inter',
    radius: 16,
    titleWeight: FontWeight.w800,
  ),
  texture: TableTexture.gradient,
  backdrop: Color(0xFF0D0818),
  backdropInk: Color(0xFFF6F1FF),
);

const List<SurfaceStyle> kSurfaces = [greenFelt, slateFelt, navyTable, woodTable, paperTable, gradientTable];
