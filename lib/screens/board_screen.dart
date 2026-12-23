import 'package:flutter/material.dart';
import '../i18n.dart';
import '../theme.dart';
import '../game/engine.dart';
import '../game/ai.dart';
import '../ui/tile_view.dart';
import 'result_screen.dart';

class BoardScreen extends StatefulWidget {
  BoardScreen({super.key, required this.engine, this.me = 0, this.online = false});

  final GameEngine engine;
  final int me;
  final bool online;

  factory BoardScreen.offlineDemo({int players = 4, bool teams = false}) {
    final list = <Player>[
      Player(name: 'أنت', isBot: false, team: teams ? 1 : 0),
      Player(name: 'أحمد', isBot: true, team: teams ? 2 : 0),
      Player(name: 'أسامة', isBot: true, team: teams ? 1 : 0),
      Player(name: 'حمزة', isBot: true, team: teams ? 2 : 0),
    ].take(players).toList();
    final engine = GameEngine(players: list, targetScore: 100);
    engine.startRound();
    engine.chain
      ..clear()
      ..addAll(const [Tile(6, 6), Tile(6, 3), Tile(3, 5), Tile(5, 5), Tile(5, 1), Tile(1, 4), Tile(4, 4), Tile(4, 2)]);
    engine.players[0].hand
      ..clear()
      ..addAll(const [Tile(2, 6), Tile(2, 2), Tile(0, 6), Tile(1, 1), Tile(3, 6)]);
    if (list.length > 1) engine.players[1].hand..clear()..addAll(const [Tile(0, 0), Tile(0, 3), Tile(2, 5)]);
    if (list.length > 2) engine.players[2].hand..clear()..addAll(const [Tile(0, 1), Tile(0, 4)]);
    if (list.length > 3) engine.players[3].hand..clear()..addAll(const [Tile(0, 2), Tile(1, 6), Tile(2, 3)]);
    engine.boneyard
      ..clear()
      ..addAll(const [Tile(0, 5), Tile(1, 2), Tile(2, 4), Tile(3, 3), Tile(0, 6), Tile(1, 5)]);
    engine.current = 0;
    return BoardScreen(engine: engine);
  }

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  final DominoAi ai = const DominoAi();
  Tile? selected;

  GameEngine get engine => widget.engine;

  void _play(Tile tile, bool left) {
    setState(() {
      engine.play(tile, left: left);
      selected = null;
    });
    _afterMove();
  }

  void _afterMove() {
    if (engine.roundOver) {
      _showResult();
      return;
    }
    if (engine.current != widget.me && engine.players[engine.current].isBot) {
      Future.delayed(const Duration(milliseconds: 600), _botTurn);
    }
  }

  void _botTurn() {
    if (!mounted || engine.roundOver) return;
    final move = ai.choose(engine, engine.current);
    setState(() {
      if (move != null) {
        engine.play(move.tile, left: move.left);
      } else if (engine.mustDraw) {
        engine.draw();
      } else {
        engine.pass();
      }
    });
    if (engine.roundOver) {
      _showResult();
    } else if (engine.current != widget.me) {
      Future.delayed(const Duration(milliseconds: 600), _botTurn);
    }
  }

  void _showResult() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ResultScreen(engine: engine, me: widget.me)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final myTurn = engine.current == widget.me && !engine.roundOver;
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(color: AppColors.bg),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: AppColors.surface, shape: BoxShape.circle, border: Border.all(color: AppColors.line)),
                        child: const Icon(Icons.close_rounded, size: 17, color: AppColors.muted),
                      ),
                    ),
                    const SizedBox(width: 10),
                    _Chip(text: '${S.t('round')} ${engine.round}'),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        reverse: true,
                        child: Row(
                          children: [
                            for (var i = 0; i < engine.players.length; i++)
                              Padding(
                                padding: const EdgeInsetsDirectional.only(start: 6),
                                child: _ScoreChip(
                                  name: engine.players[i].name,
                                  score: engine.players[i].score,
                                  active: engine.current == i,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 62,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  children: [
                    for (var i = 0; i < engine.players.length; i++)
                      if (i != widget.me)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 10),
                          child: _Opponent(
                            name: engine.players[i].name,
                            count: engine.players[i].hand.length,
                            active: engine.current == i,
                          ),
                        ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(26),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF122019), Color(0xFF0C1512)],
                      ),
                      border: Border.all(color: const Color(0xFF1C2A24)),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.5), blurRadius: 26, offset: const Offset(0, 12))],
                    ),
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 3,
                          runSpacing: 6,
                          children: [
                            for (final t in engine.chain) TileView(tile: t, width: 44, vertical: t.isDouble),
                          ],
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
                        color: myTurn ? AppColors.accent : AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        myTurn ? S.t('yourTurn') : S.t('theirTurn'),
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: myTurn ? AppColors.ink : AppColors.muted,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text('${S.t('boneyard')} · ${engine.boneyard.length}', style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: AppColors.muted)),
                  ],
                ),
              ),
              SizedBox(
                height: 114,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
                  itemCount: engine.players[widget.me].hand.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, i) {
                    final tile = engine.players[widget.me].hand[i];
                    final can = engine.canPlay(tile);
                    return GestureDetector(
                      onTap: () {
                        if (!can) return;
                        setState(() => selected = selected == tile ? null : tile);
                      },
                      child: TileView(
                        tile: tile,
                        width: 40,
                        selected: selected == tile,
                        playable: can,
                      ),
                    );
                  },
                ),
              ),
              if (selected != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                  child: Row(
                    children: [
                      Expanded(child: _EndButton(label: S.t('left'), onTap: () => _play(selected!, true))),
                      const SizedBox(width: 10),
                      Expanded(child: _EndButton(label: S.t('right'), onTap: () => _play(selected!, false))),
                    ],
                  ),
                )
              else if (myTurn && (engine.mustDraw || engine.mustPass))
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                  child: SizedBox(
                    height: 46,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.surfaceHigh,
                        foregroundColor: AppColors.text,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        setState(() {
                          if (engine.mustDraw) {
                            engine.draw();
                          } else {
                            engine.pass();
                          }
                        });
                        _afterMove();
                      },
                      child: Text(engine.mustDraw ? S.t('draw') : S.t('pass'), style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.text)),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.line)),
      child: Text(text, style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: AppColors.muted)),
    );
  }
}

class _ScoreChip extends StatelessWidget {
  const _ScoreChip({required this.name, required this.score, required this.active});
  final String name;
  final int score;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: active ? AppColors.accent.withValues(alpha: 0.16) : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: active ? AppColors.accent.withValues(alpha: 0.5) : AppColors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(name, style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: AppColors.muted)),
          const SizedBox(width: 6),
          Text('$score', style: latinStyle(12, weight: FontWeight.w700, color: active ? AppColors.accent : AppColors.text)),
        ],
      ),
    );
  }
}

class _Opponent extends StatelessWidget {
  const _Opponent({required this.name, required this.count, required this.active});
  final String name;
  final int count;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: active ? AppColors.surfaceHigh : AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: active ? AppColors.accent.withValues(alpha: 0.5) : AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? AppColors.accent.withValues(alpha: 0.18) : AppColors.surfaceHigh,
            ),
            child: Icon(Icons.layers_rounded, size: 15, color: active ? AppColors.accent : AppColors.muted),
          ),
          const SizedBox(width: 9),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(name, style: latinStyle(11.5, weight: FontWeight.w600)),
              Text('$count ${S.t('tiles')}', style: TextStyle(fontFamily: 'Cairo', fontSize: 9.5, color: AppColors.muted)),
            ],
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
