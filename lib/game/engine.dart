import 'dart:math';

class Tile {
  final int a;
  final int b;
  const Tile(this.a, this.b);
  int get pips => a + b;
  bool get isDouble => a == b;
  bool matchesValue(int v) => a == v || b == v;
  Tile flipped() => Tile(b, a);
  String get key => a <= b ? '$a-$b' : '$b-$a';
  @override
  String toString() => '[$a|$b]';
}

List<Tile> fullSet() {
  final tiles = <Tile>[];
  for (var i = 0; i <= 6; i++) {
    for (var j = i; j <= 6; j++) {
      tiles.add(Tile(i, j));
    }
  }
  return tiles;
}

class Player {
  Player({required this.name, required this.isBot, this.team = 0});
  final String name;
  final bool isBot;
  final int team;
  final List<Tile> hand = [];
  int score = 0;
  int get pips => hand.fold(0, (s, t) => s + t.pips);
  bool get isOut => hand.isEmpty;
}

class SeatMove {
  const SeatMove(this.tile, {this.left = false});
  final Tile tile;
  final bool left;
}

class RoundResult {
  const RoundResult({required this.winnerIndex, required this.points, required this.blocked, required this.matchOver});
  final int winnerIndex;
  final int points;
  final bool blocked;
  final bool matchOver;
}

/// How a round ends when nobody can move.
enum GameMode {
  /// Draw: a player who cannot move takes a tile from the boneyard.
  draw,

  /// Block: no drawing at all; a player who cannot move passes, and the round
  /// is blocked once every player has passed.
  block,
}

/// Draw/block dominoes rules, double-six set, 2-4 players, optional teams.
class GameEngine {
  GameEngine({required this.players, this.targetScore = 100, this.mode = GameMode.draw, Random? random})
      : _random = random ?? Random();

  final List<Player> players;
  final int targetScore;
  final GameMode mode;
  final Random _random;

  final List<Tile> boneyard = [];
  final List<Tile> chain = [];
  int current = 0;
  int passes = 0;
  int round = 1;
  bool roundOver = false;
  RoundResult? lastResult;
  String? lastAction;

  int get leftEnd => chain.isEmpty ? -1 : chain.first.a;
  int get rightEnd => chain.isEmpty ? -1 : chain.last.b;
  bool get teamsMode => players.any((p) => p.team != 0);

  void startRound() {
    boneyard.clear();
    chain.clear();
    roundOver = false;
    lastResult = null;
    passes = 0;
    for (final p in players) {
      p.hand.clear();
    }
    final deck = fullSet()..shuffle(_random);
    for (var i = 0; i < 7; i++) {
      for (final p in players) {
        if (deck.isNotEmpty) p.hand.add(deck.removeLast());
      }
    }
    boneyard.addAll(deck);
    for (final p in players) {
      p.hand.sort((x, y) => y.pips.compareTo(x.pips));
    }
    current = _startingPlayer();
    lastAction = null;
  }

  int _startingPlayer() {
    var best = 0;
    var bestRank = -1;
    for (var i = 0; i < players.length; i++) {
      for (final t in players[i].hand) {
        final rank = t.isDouble ? 100 + t.a : t.pips;
        if (rank > bestRank) {
          bestRank = rank;
          best = i;
        }
      }
    }
    return best;
  }

  bool canPlay(Tile t) {
    if (chain.isEmpty) return true;
    return t.matchesValue(leftEnd) || t.matchesValue(rightEnd);
  }

  bool get mustDraw {
    if (mode == GameMode.block) return false;
    if (chain.isEmpty) return false;
    if (players[current].hand.any(canPlay)) return false;
    return boneyard.isNotEmpty;
  }

  bool get mustPass =>
      chain.isNotEmpty && !players[current].hand.any(canPlay) && (mode == GameMode.block || boneyard.isEmpty);

  bool play(Tile tile, {required bool left}) {
    if (roundOver) return false;
    final p = players[current];
    if (!p.hand.contains(tile) || !canPlay(tile)) return false;
    if (chain.isEmpty) {
      chain.add(tile);
      p.hand.remove(tile);
    } else if (left) {
      if (tile.b == leftEnd) {
        chain.insert(0, tile);
      } else if (tile.a == leftEnd) {
        chain.insert(0, tile.flipped());
      } else {
        return false;
      }
      p.hand.remove(tile);
    } else {
      if (tile.a == rightEnd) {
        chain.add(tile);
      } else if (tile.b == rightEnd) {
        chain.add(tile.flipped());
      } else {
        return false;
      }
      p.hand.remove(tile);
    }
    passes = 0;
    if (p.hand.isEmpty) {
      _finishRound(winner: current, blocked: false);
      return true;
    }
    _next();
    return true;
  }

  void draw() {
    if (mode == GameMode.block || boneyard.isEmpty || roundOver) return;
    players[current].hand.add(boneyard.removeLast());
  }

  void pass() {
    if (roundOver) return;
    passes++;
    if (passes >= players.length) {
      _finishBlocked();
      return;
    }
    _next();
  }

  void _next() => current = (current + 1) % players.length;

  void _finishBlocked() {
    var best = 0;
    for (var i = 1; i < players.length; i++) {
      if (players[i].pips < players[best].pips) best = i;
    }
    _finishRound(winner: best, blocked: true);
  }

  void _finishRound({required int winner, required bool blocked}) {
    var points = 0;
    for (var i = 0; i < players.length; i++) {
      if (i == winner) continue;
      if (teamsMode && players[i].team == players[winner].team) continue;
      points += players[i].pips;
    }
    players[winner].score += points;
    roundOver = true;
    lastResult = RoundResult(
      winnerIndex: winner,
      points: points,
      blocked: blocked,
      matchOver: players[winner].score >= targetScore,
    );
  }

  void nextRound() {
    if (lastResult == null || lastResult!.matchOver) return;
    round++;
    startRound();
  }
}
