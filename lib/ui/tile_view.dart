import 'package:flutter/material.dart';
import '../theme.dart';
import '../game/engine.dart';

/// A domino tile drawn with pips. [vertical] means long side up (doubles on the board).
class TileView extends StatelessWidget {
  const TileView({
    super.key,
    required this.tile,
    this.width = 54,
    this.vertical = false,
    this.selected = false,
    this.playable = true,
    this.faceDown = false,
  });

  final Tile? tile;
  final double width;
  final bool vertical;
  final bool selected;
  final bool playable;
  final bool faceDown;

  @override
  Widget build(BuildContext context) {
    final w = width;
    final h = w * 2;
    final tileSize = Size(vertical ? h : w, vertical ? w : h);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      transform: Matrix4.translationValues(0, selected ? -14 : 0, 0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(w * 0.18),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: selected ? 22 : 12, offset: Offset(0, selected ? 10 : 6)),
        ],
      ),
      child: CustomPaint(
        size: tileSize,
        painter: _TilePainter(tile: tile, vertical: vertical, faceDown: faceDown, playable: playable),
      ),
    );
  }
}

class _TilePainter extends CustomPainter {
  _TilePainter({this.tile, required this.vertical, required this.faceDown, required this.playable});
  final Tile? tile;
  final bool vertical;
  final bool faceDown;
  final bool playable;

  static const Map<int, List<Offset>> _pips = {
    0: [],
    1: [Offset(0.5, 0.5)],
    2: [Offset(0.28, 0.28), Offset(0.72, 0.72)],
    3: [Offset(0.26, 0.26), Offset(0.5, 0.5), Offset(0.74, 0.74)],
    4: [Offset(0.28, 0.28), Offset(0.72, 0.28), Offset(0.28, 0.72), Offset(0.72, 0.72)],
    5: [Offset(0.26, 0.26), Offset(0.74, 0.26), Offset(0.5, 0.5), Offset(0.26, 0.74), Offset(0.74, 0.74)],
    6: [Offset(0.3, 0.22), Offset(0.7, 0.22), Offset(0.3, 0.5), Offset(0.7, 0.5), Offset(0.3, 0.78), Offset(0.7, 0.78)],
  };

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.shortestSide * 0.18));
    if (faceDown) {
      canvas.drawRRect(rrect, Paint()..color = AppColors.surfaceHigh);
      final p = Paint()..color = AppColors.line..style = PaintingStyle.stroke..strokeWidth = 1.5;
      canvas.drawRRect(rrect.deflate(4), p);
      return;
    }
    canvas.drawRRect(rrect, Paint()..color = AppColors.tile);
    final edge = Paint()
      ..color = AppColors.tileEdge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRRect(rrect.deflate(0.5), edge);
    final divider = Paint()
      ..color = AppColors.pip.withValues(alpha: 0.22)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final a = tile?.a ?? 0;
    final b = tile?.b ?? 0;
    if (vertical) {
      canvas.drawLine(Offset(size.width * 0.5, 6), Offset(size.width * 0.5, size.height - 6), divider);
      _drawFace(canvas, Rect.fromLTWH(0, 0, size.width, size.height / 2), a);
      _drawFace(canvas, Rect.fromLTWH(0, size.height / 2, size.width, size.height / 2), b);
    } else {
      canvas.drawLine(Offset(6, size.height * 0.5), Offset(size.width - 6, size.height * 0.5), divider);
      _drawFace(canvas, Rect.fromLTWH(0, 0, size.width, size.height / 2), a);
      _drawFace(canvas, Rect.fromLTWH(0, size.height / 2, size.width, size.height / 2), b);
    }
  }

  void _drawFace(Canvas canvas, Rect rect, int value) {
    final pips = _pips[value] ?? const [];
    final dot = Paint()..color = AppColors.pip;
    final radius = rect.shortestSide * 0.105;
    final inner = rect.deflate(rect.shortestSide * 0.18);
    for (final p in pips) {
      canvas.drawCircle(Offset(inner.left + inner.width * p.dx, inner.top + inner.height * p.dy), radius, dot);
    }
  }

  @override
  bool shouldRepaint(covariant _TilePainter old) =>
      old.tile != tile || old.vertical != vertical || old.faceDown != faceDown;
}
