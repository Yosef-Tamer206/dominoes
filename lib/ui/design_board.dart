import 'package:flutter/material.dart';
import '../theme.dart';
import '../i18n.dart';
import '../game/engine.dart';
import '../screens/home_screen.dart';
import '../screens/board_screen.dart';
import 'tile_view.dart';

class DesignBoard extends StatelessWidget {
  const DesignBoard({super.key, required this.direction, required this.number, required this.title, required this.subtitle, required this.tileNote});

  final DesignDirection direction;
  final String number;
  final String title;
  final String subtitle;
  final String tileNote;

  @override
  Widget build(BuildContext context) {
    AppColors.apply(direction);
    S.lang = 'ar';
    final theme = buildTheme('ar');
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: AppColors.bgGradient),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(34, 30, 34, 30),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 424,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 108,
                      height: 108,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha: 0.45), blurRadius: 26, offset: const Offset(0, 10))],
                      ),
                      child: Text(number, style: TextStyle(fontFamily: AppFonts.latin, fontSize: 66, fontWeight: FontWeight.w800, color: AppColors.ink)),
                    ),
                    const SizedBox(height: 22),
                    Text(title, style: titleStyle(40)),
                    const SizedBox(height: 8),
                    Text(subtitle, style: TextStyle(fontFamily: AppFonts.body, fontSize: 16, height: 1.6, color: AppColors.muted)),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Text(tileNote, style: TextStyle(fontFamily: AppFonts.body, fontSize: 13.5, height: 1.65, color: AppColors.text)),
                    ),
                    const SizedBox(height: 26),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        TileView(tile: const Tile(6, 6), width: 62, vertical: true, skin: AppColors.tileSkin),
                        const SizedBox(width: 14),
                        TileView(tile: const Tile(0, 5), width: 62, skin: AppColors.tileSkin),
                        const SizedBox(width: 14),
                        TileView(tile: const Tile(3, 1), width: 62, skin: AppColors.tileSkin),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        TileView(tile: const Tile(2, 4), width: 62, skin: AppColors.tileSkin),
                        const SizedBox(width: 14),
                        TileView(tile: const Tile(6, 3), width: 62, skin: AppColors.tileSkin),
                        const SizedBox(width: 14),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TileView(tile: const Tile(4, 2), width: 62, selected: true, skin: AppColors.tileSkin),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text('٦|٦ مزدوج · ٠|٥ بطرف فاضي · ٣|١ · ٢|٤ · ٦|٣ · ٤|٢ مختار (مرفوع)',
                        style: TextStyle(fontFamily: AppFonts.body, fontSize: 11.5, color: AppColors.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 26),
              _Phone(theme: theme, child: const HomeScreen()),
              const SizedBox(width: 26),
              _Phone(theme: theme, child: BoardScreen.offlineDemo()),
            ],
          ),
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
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(44),
        border: Border.all(color: AppColors.line, width: 2),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 40, offset: const Offset(0, 18))],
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
