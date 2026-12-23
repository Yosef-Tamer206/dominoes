import 'package:flutter/material.dart';
import '../i18n.dart';
import '../theme.dart';
import '../game/engine.dart';
import '../ui/common.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.engine, this.me = 0});

  final GameEngine engine;
  final int me;

  @override
  Widget build(BuildContext context) {
    final result = engine.lastResult;
    final winner = result == null ? null : engine.players[result.winnerIndex];
    final iWon = result != null && result.winnerIndex == me;
    return Scaffold(
      body: ScreenBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(),
                Container(
                  width: 96,
                  height: 96,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.accent.withValues(alpha: 0.14),
                    border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
                  ),
                  child: Icon(Icons.emoji_events_rounded, size: 44, color: AppColors.accent),
                ),
                const SizedBox(height: 22),
                Text(
                  iWon ? S.t('won') : S.t('lost'),
                  textAlign: TextAlign.center,
                  style: titleStyle(32, weight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Text(
                  winner == null
                      ? ''
                      : '${winner.name} · ${result!.points} ${S.t('points')}${result.blocked ? ' · ${S.t('blocked')}' : ''}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: AppFonts.body, fontSize: 13.5, color: AppColors.muted),
                ),
                const SizedBox(height: 26),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < engine.players.length; i++)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          child: Row(
                            children: [
                              Text(engine.players[i].name, style: TextStyle(fontFamily: AppFonts.body, fontSize: 13.5, color: AppColors.text)),
                              const Spacer(),
                              Text('${engine.players[i].score}', style: latinStyle(15, weight: FontWeight.w800, color: i == me ? AppColors.accent : AppColors.text)),
                            ],
                          ),
                        ),
                    ],
                  ),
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
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(S.t('again'), style: TextStyle(fontFamily: AppFonts.body, fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.ink)),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
                  child: Text(S.t('home'), style: TextStyle(fontFamily: AppFonts.body, fontSize: 13, color: AppColors.muted)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
