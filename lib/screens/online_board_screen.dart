import 'package:flutter/material.dart';
import '../i18n.dart';
import '../theme.dart';
import '../game/engine.dart';
import '../ui/tile_view.dart';
import '../data/room_service.dart';

class OnlineBoardScreen extends StatefulWidget {
  const OnlineBoardScreen({super.key, required this.room});
  final OnlineRoom room;

  @override
  State<OnlineBoardScreen> createState() => _OnlineBoardScreenState();
}

class _OnlineBoardScreenState extends State<OnlineBoardScreen> {
  Tile? selected;

  OnlineRoom get room => widget.room;

  @override
  void initState() {
    super.initState();
    room.start();
  }

  @override
  void dispose() {
    room.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: room,
      builder: (context, _) {
        final players = room.players;
        final others = players.where((p) => p.id != room.myId).toList();
        final hand = room.myHand;
        final finished = room.status == 'finished';
        return Scaffold(
          body: DecoratedBox(
            decoration: const BoxDecoration(color: AppColors.bg),
            child: SafeArea(
              child: Stack(
                children: [
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.of(context).pop(),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, border: Border.all(color: AppColors.line)),
                                child: const Icon(Icons.close_rounded, size: 17, color: AppColors.muted),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.line)),
                              child: Text('${S.t('room')} ${room.code} · v${room.version}', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: AppColors.muted)),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: room.isMyTurn ? AppColors.accent.withValues(alpha: 0.16) : AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: room.isMyTurn ? AppColors.accent.withValues(alpha: 0.5) : AppColors.line),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(S.t('you'), style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: AppColors.muted)),
                                  const SizedBox(width: 6),
                                  Text('${room.scoreOf(room.myId)}', style: latinStyle(12, weight: FontWeight.w700, color: room.isMyTurn ? AppColors.accent : AppColors.text)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18),
                        child: Row(
                          children: [
                            for (final p in others)
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsetsDirectional.only(end: 8),
                                  child: _Opponent(
                                    name: p.name,
                                    count: room.handCountOf(p.id),
                                    score: room.scoreOf(p.id),
                                    active: room.isMyTurn == false && room.turn < players.length && players[room.turn].id == p.id,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(26),
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [Color(0xFF122019), Color(0xFF0C1512)],
                              ),
                              border: Border.all(color: const Color(0xFF1C2A24)),
                            ),
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: room.chain.isEmpty
                                    ? Text(S.isAr ? 'ابدأ بأي حجر' : 'Play any tile', style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: AppColors.muted))
                                    : Wrap(
                                        alignment: WrapAlignment.center,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        spacing: 3,
                                        runSpacing: 6,
                                        children: [for (final t in room.chain) TileView(tile: t, width: 42, vertical: t.isDouble)],
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: room.isMyTurn ? AppColors.accent : AppColors.surface,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                room.isMyTurn ? S.t('yourTurn') : S.t('theirTurn'),
                                style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, fontWeight: FontWeight.w700, color: room.isMyTurn ? AppColors.ink : AppColors.muted),
                              ),
                            ),
                            const Spacer(),
                            Text('${S.t('boneyard')} · ${room.boneyardCount}', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.muted)),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 114,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
                          itemCount: hand.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 8),
                          itemBuilder: (context, i) {
                            final tile = hand[i];
                            final can = room.canPlay(tile);
                            return GestureDetector(
                              onTap: can ? () => setState(() => selected = selected == tile ? null : tile) : null,
                              child: TileView(tile: tile, width: 40, selected: selected == tile, playable: can),
                            );
                          },
                        ),
                      ),
                      if (selected != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                          child: Row(
                            children: [
                              Expanded(child: _EndButton(label: S.t('left'), onTap: () => _play(selected!, true))),
                              const SizedBox(width: 10),
                              Expanded(child: _EndButton(label: S.t('right'), onTap: () => _play(selected!, false))),
                            ],
                          ),
                        )
                      else if (room.isMyTurn && hand.isNotEmpty && !hand.any(room.canPlay))
                        Padding(
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                          child: SizedBox(
                            height: 46,
                            child: FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.surfaceHigh,
                                foregroundColor: AppColors.text,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                              ),
                              onPressed: () => room.boneyardCount > 0 ? room.draw() : room.pass(),
                              child: Text(room.boneyardCount > 0 ? S.t('draw') : S.t('pass'), style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text)),
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 10),
                    ],
                  ),
                  if (finished) _ResultOverlay(room: room),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _play(Tile tile, bool left) {
    setState(() => selected = null);
    room.play(tile, left: left);
  }
}

class _ResultOverlay extends StatelessWidget {
  const _ResultOverlay({required this.room});
  final OnlineRoom room;

  @override
  Widget build(BuildContext context) {
    final last = room.lastRound ?? const {};
    final winnerId = last['winner'] as String? ?? '';
    final points = last['points'] as int? ?? 0;
    final blocked = last['blocked'] as bool? ?? false;
    final iWon = winnerId == room.myId;
    final scores = (last['scores'] as Map?) ?? const {};
    return Positioned.fill(
      child: Container(
        color: AppColors.bg.withValues(alpha: 0.92),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 92,
              height: 92,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent.withValues(alpha: 0.14),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.4)),
              ),
              child: const Icon(Icons.emoji_events_rounded, size: 42, color: AppColors.accent),
            ),
            const SizedBox(height: 20),
            Text(iWon ? S.t('won') : S.t('lost'), style: titleStyle(30, weight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              '$points ${S.t('points')}${blocked ? ' · ${S.t('blocked')}' : ''}',
              style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: AppColors.muted),
            ),
            const SizedBox(height: 22),
            for (final p in room.players)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Text(p.name, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, color: AppColors.text)),
                    const Spacer(),
                    Text('${scores[p.id] ?? room.scoreOf(p.id)}', style: latinStyle(15, weight: FontWeight.w800, color: p.id == room.myId ? AppColors.accent : AppColors.text)),
                  ],
                ),
              ),
            const SizedBox(height: 26),
            SizedBox(
              height: 52,
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  foregroundColor: AppColors.ink,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(S.t('home'), style: TextStyle(fontFamily: 'Cairo', fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.ink)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Opponent extends StatelessWidget {
  const _Opponent({required this.name, required this.count, required this.score, required this.active});
  final String name;
  final int count;
  final int score;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: active ? AppColors.surfaceHigh : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: active ? AppColors.accent.withValues(alpha: 0.5) : AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? AppColors.accent.withValues(alpha: 0.18) : AppColors.surfaceHigh,
            ),
            child: Icon(Icons.layers_rounded, size: 14, color: active ? AppColors.accent : AppColors.muted),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.text)),
                Text('$count ${S.t('tiles')} · $score', style: TextStyle(fontFamily: 'Cairo', fontSize: 9.5, color: AppColors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EndButton extends StatelessWidget {
  const _EndButton({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.ink,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onTap,
        child: Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.ink)),
      ),
    );
  }
}
