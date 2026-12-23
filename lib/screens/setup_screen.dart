import 'package:flutter/material.dart';
import '../i18n.dart';
import '../theme.dart';
import '../game/engine.dart';
import '../ui/common.dart';
import 'board_screen.dart';

/// Everything chosen before a game starts: rules, table size, and who plays.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  GameMode mode = GameMode.draw;
  int players = 4;
  bool teams = false;
  bool bots = true;

  void _start() {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => BoardScreen.offlineDemo(players: players, teams: teams, bots: bots, mode: mode),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ScreenBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, border: Border.all(color: AppColors.line)),
                        child: Icon(Icons.arrow_back_rounded, size: 18, color: AppColors.text),
                      ),
                    ),
                    const Spacer(),
                    Text(S.t('setup'), style: titleStyle(20, weight: FontWeight.w800)),
                    const Spacer(),
                    const SizedBox(width: 38),
                  ],
                ),
                const SizedBox(height: 20),
                _Label(S.t('gameMode')),
                const SizedBox(height: 10),
                _OptionCard(
                  title: S.t('drawMode'),
                  subtitle: S.t('drawModeSub'),
                  selected: mode == GameMode.draw,
                  onTap: () => setState(() => mode = GameMode.draw),
                ),
                const SizedBox(height: 10),
                _OptionCard(
                  title: S.t('blockMode'),
                  subtitle: S.t('blockModeSub'),
                  selected: mode == GameMode.block,
                  onTap: () => setState(() => mode = GameMode.block),
                ),
                const SizedBox(height: 22),
                _Label(S.t('players')),
                const SizedBox(height: 10),
                _NumberRow(
                  value: players,
                  onChanged: (v) => setState(() {
                    players = v;
                    if (players != 4) teams = false;
                  }),
                ),
                const SizedBox(height: 22),
                _Label(S.t('whoPlays')),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _OptionCard(
                        title: S.t('solo'),
                        subtitle: S.t('soloSub'),
                        selected: !teams,
                        onTap: () => setState(() => teams = false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _OptionCard(
                        title: S.t('teamsMode'),
                        subtitle: S.t('teamsSub2'),
                        selected: teams,
                        enabled: players == 4,
                        onTap: () => setState(() => teams = true),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                _Label(S.t('offline')),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _OptionCard(
                        title: S.t('vsComputer'),
                        subtitle: '',
                        selected: bots,
                        onTap: () => setState(() => bots = true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _OptionCard(
                        title: S.t('passAndPlay'),
                        subtitle: '',
                        selected: !bots,
                        onTap: () => setState(() => bots = false),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                SizedBox(
                  height: 54,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accent,
                      foregroundColor: AppColors.ink,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    ),
                    onPressed: _start,
                    child: Text(
                      S.t('startGame'),
                      style: TextStyle(fontFamily: AppFonts.body, fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.ink),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(fontFamily: AppFonts.body, fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.muted, letterSpacing: 0.2),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({required this.title, required this.subtitle, required this.selected, required this.onTap, this.enabled = true});

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final active = selected && enabled;
    return Opacity(
      opacity: enabled ? 1 : 0.4,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            color: active ? AppColors.accent.withValues(alpha: 0.16) : AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: active ? AppColors.accent : AppColors.line, width: active ? 1.6 : 1),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: TextStyle(fontFamily: AppFonts.body, fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.text)),
                    if (subtitle.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(subtitle, style: TextStyle(fontFamily: AppFonts.body, fontSize: 11, height: 1.4, color: AppColors.muted)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active ? AppColors.accent : Colors.transparent,
                  border: Border.all(color: active ? AppColors.accent : AppColors.line, width: 1.6),
                ),
                child: active ? Icon(Icons.check_rounded, size: 13, color: AppColors.ink) : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumberRow extends StatelessWidget {
  const _NumberRow({required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final n in const [2, 3, 4]) ...[
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(n),
              child: Container(
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: n == value ? AppColors.accent : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: n == value ? AppColors.accent : AppColors.line),
                ),
                child: Text(
                  '$n',
                  style: latinStyle(18, weight: FontWeight.w800, color: n == value ? AppColors.ink : AppColors.text),
                ),
              ),
            ),
          ),
          if (n != 4) const SizedBox(width: 10),
        ],
      ],
    );
  }
}
