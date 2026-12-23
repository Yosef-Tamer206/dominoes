import 'package:flutter/material.dart';
import '../i18n.dart';
import '../theme.dart';
import '../ui/common.dart';
import '../ui/tile_view.dart';
import '../game/engine.dart';
import 'lobby_screen.dart';
import 'board_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ScreenBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Row(
                  children: [BrandMark(), Spacer(), LangPill()],
                ),
                const SizedBox(height: 26),
                Text(S.t('app'), style: titleStyle(46, weight: FontWeight.w800)),
                const SizedBox(height: 10),
                Text(
                  S.t('tagline'),
                  style: TextStyle(fontFamily: AppFonts.body, fontSize: 15, height: 1.5, color: AppColors.muted),
                ),
                const SizedBox(height: 22),
                const _HeroTiles(),
                const Spacer(),
                _ModeCard(
                  icon: Icons.wifi_tethering_rounded,
                  title: S.t('online'),
                  subtitle: S.t('onlineSub'),
                  highlight: true,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const LobbyScreen()),
                  ),
                ),
                const SizedBox(height: 14),
                _ModeCard(
                  icon: Icons.groups_2_rounded,
                  title: S.t('offline'),
                  subtitle: S.t('offlineSub'),
                  onTap: () => _pickOfflineMode(context),
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.emoji_events_rounded, size: 15, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Text(S.t('target'), style: TextStyle(fontFamily: AppFonts.body, fontSize: 12.5, color: AppColors.muted)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<void> _pickOfflineMode(BuildContext context) async {
  final choice = await showModalBottomSheet<String>(
    context: context,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(S.t('chooseMode'), style: TextStyle(fontFamily: AppFonts.body, fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.text)),
            const SizedBox(height: 16),
            _ModeRow(
              icon: Icons.smart_toy_rounded,
              label: S.t('vsComputer'),
              onTap: () => Navigator.of(context).pop('bots'),
            ),
            const SizedBox(height: 10),
            _ModeRow(
              icon: Icons.people_alt_rounded,
              label: S.t('passAndPlay'),
              onTap: () => Navigator.of(context).pop('human'),
            ),
          ],
        ),
      ),
    ),
  );
  if (!context.mounted || choice == null) return;
  Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => BoardScreen.offlineDemo(bots: choice == 'bots'),
  ));
}

class _ModeRow extends StatelessWidget {
  const _ModeRow({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.surfaceHigh,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.accent),
            const SizedBox(width: 12),
            Text(label, style: TextStyle(fontFamily: AppFonts.body, fontSize: 15, color: AppColors.text)),
          ],
        ),
      ),
    );
  }
}

class _HeroTiles extends StatelessWidget {
  const _HeroTiles();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -0.26,
            child: const Opacity(opacity: 0.35, child: TileView(tile: Tile(5, 2), width: 58)),
          ),
          Transform.translate(
            offset: const Offset(0, -14),
            child: Transform.rotate(
              angle: 0.05,
              child: const TileView(tile: Tile(6, 6), width: 66),
            ),
          ),
          Transform.translate(
            offset: const Offset(58, 26),
            child: Transform.rotate(
              angle: 0.34,
              child: const Opacity(opacity: 0.55, child: TileView(tile: Tile(3, 1), width: 58)),
            ),
          ),
          Transform.translate(
            offset: const Offset(-62, 30),
            child: Transform.rotate(
              angle: -0.42,
              child: const Opacity(opacity: 0.25, child: TileView(tile: Tile(2, 4), width: 52)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.highlight = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: highlight
                  ? [AppColors.surfaceHigh, AppColors.surface]
                  : [AppColors.surface, Color.lerp(AppColors.surface, AppColors.bg, 0.45)!],
            ),
            border: Border.all(color: highlight ? AppColors.accent.withValues(alpha: 0.35) : AppColors.line),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.35), blurRadius: 22, offset: const Offset(0, 10)),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: highlight ? AppColors.accent : AppColors.surfaceHigh,
                ),
                child: Icon(icon, size: 22, color: highlight ? AppColors.ink : AppColors.text),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(fontFamily: AppFonts.body, fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: TextStyle(fontFamily: AppFonts.body, fontSize: 12.5, height: 1.4, color: AppColors.muted)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: AppColors.muted, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
