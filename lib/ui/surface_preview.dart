import 'package:flutter/material.dart';
import '../i18n.dart';
import '../theme.dart';
import '../screens/board_screen.dart';
import 'surfaces.dart';

/// One numbered board render for a table surface option.
class SurfacePreview extends StatelessWidget {
  const SurfacePreview({super.key, required this.style});

  final SurfaceStyle style;

  @override
  Widget build(BuildContext context) {
    AppColors.applyPalette(style.palette, texture: style.texture);
    S.lang = 'ar';
    final theme = buildTheme('ar');
    final ink = style.backdropInk;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        color: style.backdrop,
        child: Stack(
          children: [
            Positioned.fill(child: Center(child: _Phone(theme: theme, child: BoardScreen.offlineDemo()))),
            Positioned(
              top: 22,
              right: 26,
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: style.palette.accent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${style.number}',
                      style: TextStyle(fontFamily: 'Inter', fontSize: 34, fontWeight: FontWeight.w800, color: style.palette.ink),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(style.nameAr, style: TextStyle(fontFamily: 'Cairo', fontSize: 22, fontWeight: FontWeight.w800, color: ink)),
                      const SizedBox(height: 2),
                      Text(style.nameEn, style: TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, color: ink.withValues(alpha: 0.65))),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Phone extends StatelessWidget {
  const _Phone({required this.theme, required this.child});
  final ThemeData theme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 372,
      height: 812,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: const Color(0xFF0B0D0E),
        borderRadius: BorderRadius.circular(44),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18), width: 2),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 40, offset: const Offset(0, 18))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(38),
        child: SizedBox(
          width: 360,
          height: 800,
          child: Theme(
            data: theme,
            child: MediaQuery(
              data: const MediaQueryData(size: Size(360, 800)),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
