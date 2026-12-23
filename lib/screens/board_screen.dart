import 'package:flutter/material.dart';
import '../i18n.dart';
import '../theme.dart';
import '../game/engine.dart';
import '../game/ai.dart';
import '../ui/chain_board.dart';
import '../ui/hand_row.dart';
import '../ui/felt.dart';
import 'result_screen.dart';

class BoardScreen extends StatefulWidget {
  BoardScreen({super.key, required this.engine, this.me = 0, this.online = false});

  final GameEngine engine;
  final int me;
  final bool online;

  factory BoardScreen.offlineDemo({int players = 4, bool teams = false, bool bots = true, bool longChain = false, GameMode mode = GameMode.draw}) {
    final list = <Player>[
      Player(name: 'أنت', isBot: false, team: teams ? 1 : 0),
      Player(name: 'أحمد', isBot: bots, team: teams ? 2 : 0),
      Player(name: 'أسامة', isBot: bots, team: teams ? 1 : 0),
      Player(name: 'حمزة', isBot: bots, team: teams ? 2 : 0),
    ].take(players).toList();
    final engine = GameEngine(players: list, targetScore: 100, mode: mode);
    engine.startRound();
    engine.chain
      ..clear()
      ..addAll(longChain
          ? const [
              Tile(6, 6), Tile(6, 3), Tile(3, 5), Tile(5, 5), Tile(5, 1), Tile(1, 4),
              Tile(4, 4), Tile(4, 2), Tile(2, 0), Tile(0, 3), Tile(3, 3), Tile(3, 6),
              Tile(6, 1), Tile(1, 1), Tile(1, 0), Tile(0, 4), Tile(4, 6), Tile(6, 2),
              Tile(2, 2), Tile(2, 5), Tile(5, 0), Tile(0, 6), Tile(6, 5), Tile(5, 2),
            ]
          : const [Tile(6, 6), Tile(6, 3), Tile(3, 5), Tile(5, 5), Tile(5, 1), Tile(1, 4), Tile(4, 4), Tile(4, 2), Tile(2, 0)]);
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
    final others = [
      for (var i = 0; i < engine.players.length; i++)
        if (i != widget.me) i
    ];
    final focus = others.contains(engine.current) ? engine.current : others.first;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            GameTopBar(
              onExit: () => Navigator.of(context).maybePop(),
              leftName: engine.players[widget.me].name,
              leftScore: engine.players[widget.me].score,
              leftActive: myTurn,
              rightName: engine.players[focus].name,
              rightScore: engine.players[focus].score,
              rightActive: engine.current == focus,
              round: engine.round,
              target: engine.targetScore,
              boneyard: engine.boneyard.length,
            ),
            Expanded(
              child: FeltBackground(
                child: Column(
                  children: [
                    OpponentRacks(players: engine.players, me: widget.me, current: engine.current),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
                        child: Center(child: ChainBoard(chain: engine.chain)),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 2, 16, 0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: myTurn ? AppColors.accent : Colors.black.withValues(alpha: 0.22),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              myTurn ? S.t('yourTurn') : S.t('theirTurn'),
                              style: TextStyle(
                                fontFamily: AppFonts.body,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: myTurn ? AppColors.ink : Colors.white,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${engine.players[widget.me].hand.length} ${S.t('tiles')}',
                            style: TextStyle(fontFamily: AppFonts.body, fontSize: 11.5, color: Colors.white.withValues(alpha: 0.88)),
                          ),
                        ],
                      ),
                    ),
                    HandRow(
                      tiles: engine.players[widget.me].hand,
                      selected: selected,
                      canPlay: engine.canPlay,
                      onTap: (tile) => setState(() => selected = selected == tile ? null : tile),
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
                              backgroundColor: AppColors.accent,
                              foregroundColor: AppColors.ink,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
                            child: Text(
                              engine.mustDraw ? S.t('draw') : S.t('pass'),
                              style: TextStyle(fontFamily: AppFonts.body, fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.ink),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dark green header: home, both players with scores, round and target, boneyard.
class GameTopBar extends StatelessWidget {
  const GameTopBar({
    super.key,
    required this.onExit,
    required this.leftName,
    required this.leftScore,
    required this.leftActive,
    required this.rightName,
    required this.rightScore,
    required this.rightActive,
    required this.round,
    required this.target,
    required this.boneyard,
  });

  final VoidCallback onExit;
  final String leftName;
  final int leftScore;
  final bool leftActive;
  final String rightName;
  final int rightScore;
  final bool rightActive;
  final int round;
  final int target;
  final int boneyard;

  @override
  Widget build(BuildContext context) {
    final top = Color.lerp(AppColors.table, Colors.black, 0.58)!;
    final bottom = Color.lerp(AppColors.table, Colors.black, 0.68)!;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [top, bottom]),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.28), blurRadius: 12, offset: const Offset(0, 4))],
      ),
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _SquareButton(icon: Icons.home_rounded, onTap: onExit),
          const SizedBox(width: 8),
          Expanded(child: _PlayerBlock(name: leftName, score: leftScore, active: leftActive, alignEnd: false)),
          _RoundBlock(round: round, target: target),
          Expanded(child: _PlayerBlock(name: rightName, score: rightScore, active: rightActive, alignEnd: true)),
          const SizedBox(width: 8),
          _BoneyardBadge(count: boneyard),
        ],
      ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  const _SquareButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.25), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: Icon(icon, size: 19, color: const Color(0xFF23282B)),
      ),
    );
  }
}

class _PlayerBlock extends StatelessWidget {
  const _PlayerBlock({required this.name, required this.score, required this.active, required this.alignEnd});
  final String name;
  final int score;
  final bool active;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: AppFonts.body,
            fontSize: 12.5,
            fontWeight: active ? FontWeight.w800 : FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: 22,
          width: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.32),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: active ? AppColors.accent : Colors.white.withValues(alpha: 0.16)),
          ),
          child: Text('$score', style: latinStyle(12, weight: FontWeight.w800, color: Colors.white)),
        ),
      ],
    );
  }
}

class _RoundBlock extends StatelessWidget {
  const _RoundBlock({required this.round, required this.target});
  final int round;
  final int target;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${S.t('round')} $round',
            style: TextStyle(fontFamily: AppFonts.body, fontSize: 12.5, fontWeight: FontWeight.w700, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Container(
            height: 22,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(11)),
            child: Text('$target', style: latinStyle(12, weight: FontWeight.w800, color: AppColors.ink)),
          ),
        ],
      ),
    );
  }
}

class _BoneyardBadge extends StatelessWidget {
  const _BoneyardBadge({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 13,
          height: 22,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: Colors.black.withValues(alpha: 0.14), width: 0.5),
          ),
          child: Center(
            child: Container(width: 13, height: 1, color: Colors.black.withValues(alpha: 0.35)),
          ),
        ),
        const SizedBox(height: 3),
        Container(
          width: 30,
          height: 18,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.32), borderRadius: BorderRadius.circular(9)),
          child: Text('$count', style: latinStyle(11, weight: FontWeight.w800, color: Colors.white)),
        ),
      ],
    );
  }
}

/// Each opponent's rack, drawn as small face-down tiles with their name and count.
class OpponentRacks extends StatelessWidget {
  const OpponentRacks({super.key, required this.players, required this.me, required this.current});
  final List<Player> players;
  final int me;
  final int current;

  @override
  Widget build(BuildContext context) {
    final others = [
      for (var i = 0; i < players.length; i++)
        if (i != me) i
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final i in others)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var k = 0; k < players[i].hand.length.clamp(0, 7); k++)
                        Container(
                          width: 20,
                          height: 10,
                          margin: const EdgeInsets.symmetric(horizontal: 1.5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(2),
                            border: Border.all(color: Colors.black.withValues(alpha: 0.14), width: 0.5),
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.18), blurRadius: 3, offset: const Offset(0, 1))],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${players[i].name} · ${players[i].hand.length}',
                    style: TextStyle(
                      fontFamily: AppFonts.body,
                      fontSize: 10.5,
                      fontWeight: current == i ? FontWeight.w800 : FontWeight.w600,
                      color: current == i ? AppColors.accent : AppColors.text.withValues(alpha: 0.85),
                    ),
                  ),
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
        child: Text(label, style: TextStyle(fontFamily: AppFonts.body, fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.ink)),
      ),
    );
  }
}
