import 'dart:math';
import 'engine.dart';

/// Keeps doubles for later, dumps heavy tiles, prefers ends it can follow up.
class DominoAi {
  const DominoAi();

  SeatMove? choose(GameEngine engine, int playerIndex) {
    final hand = engine.players[playerIndex].hand;
    final legal = hand.where(engine.canPlay).toList();
    if (legal.isEmpty) return null;
    if (engine.chain.isEmpty) {
      final doubles = legal.where((t) => t.isDouble).toList();
      if (doubles.isNotEmpty) return SeatMove(doubles.first);
      final sorted = [...legal]..sort((a, b) => b.pips.compareTo(a.pips));
      return SeatMove(sorted.first);
    }
    var bestTile = legal.first;
    var bestScore = -9999;
    var bestLeft = false;
    for (final t in legal) {
      for (final left in [true, false]) {
        final end = left ? engine.leftEnd : engine.rightEnd;
        if (!t.matchesValue(end)) continue;
        final other = t.a == end ? t.b : t.a;
        final keeps = hand.where((h) => h != t && h.matchesValue(other)).length;
        var score = t.pips + keeps * 3;
        if (t.isDouble) score -= 2;
        if (score > bestScore) {
          bestScore = score;
          bestTile = t;
          bestLeft = left;
        }
      }
    }
    if (bestScore == -9999) return SeatMove(legal[Random().nextInt(legal.length)]);
    return SeatMove(bestTile, left: bestLeft);
  }
}
