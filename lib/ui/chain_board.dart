import 'package:flutter/material.dart';
import '../theme.dart';
import '../game/engine.dart';
import 'tile_view.dart';

/// One tile on the table: where it sits and which way its long axis points.
class _Placed {
  _Placed(this.tile, this.rect, this.vertical);
  final Tile tile;
  final Rect rect;
  final bool vertical;
}

/// A laid-out chain: every tile's box, and the size the chain needs.
class _ChainLayout {
  _ChainLayout(this.placed, this.size);
  final List<_Placed> placed;
  final Size size;
}

/// Lays the chain out the way a real domino line runs: pieces flush along the
/// line, the line turning down at the edge with a single piece that bridges the
/// two rows, so the whole chain reads as one continuous path. Doubles stand
/// across the line.
class ChainBoard extends StatelessWidget {
  const ChainBoard({super.key, required this.chain, this.maxRows = 7});

  final List<Tile> chain;
  final int maxRows;

  @override
  Widget build(BuildContext context) {
    if (chain.isEmpty) {
      return Text(
        'ابدأ بأي حجر',
        style: TextStyle(fontFamily: AppFonts.body, fontSize: 13, color: Colors.white.withValues(alpha: 0.92)),
      );
    }
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;
        _ChainLayout? best;
        for (var u = 44.0; u >= 11.0; u -= 0.5) {
          final layout = _layout(u, maxWidth, rtl);
          if (layout == null) continue;
          best = layout;
          if (layout.size.height <= maxHeight && layout.size.width <= maxWidth) break;
        }
        if (best == null) return const SizedBox.shrink();
        return SizedBox(
          width: maxWidth,
          height: maxHeight,
          child: Center(
            child: SizedBox(
              width: best.size.width,
              height: best.size.height,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final p in best.placed)
                    Positioned(
                      left: p.rect.left,
                      top: p.rect.top,
                      width: p.rect.width,
                      height: p.rect.height,
                      child: TileView(
                        tile: p.tile,
                        width: p.vertical ? p.rect.width : p.rect.height,
                        vertical: p.vertical,
                        skin: AppColors.tileSkin,
                      ),
                    ),
                  if (best.placed.isNotEmpty) _openEndBadge(best, first: true, unit: best.placed.first.rect.shortestSide, rtl: rtl),
                  if (best.placed.isNotEmpty) _openEndBadge(best, first: false, unit: best.placed.last.rect.shortestSide, rtl: rtl),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _openEndBadge(_ChainLayout layout, {required bool first, required double unit, required bool rtl}) {
    final p = first ? layout.placed.first : layout.placed.last;
    final value = first ? chain.first.a : chain.last.b;
    final r = p.rect;
    final size = unit * 0.42;
    double left;
    double top;
    if (first) {
      left = p.vertical ? r.center.dx - size / 2 : (rtl ? r.right - size : r.left);
      top = r.top - size - unit * 0.08;
    } else {
      left = p.vertical ? r.center.dx - size / 2 : (rtl ? r.left : r.right - size);
      top = r.bottom + unit * 0.08;
    }
    return Positioned(
      left: left.clamp(0.0, layout.size.width - size),
      top: top.clamp(0.0, layout.size.height - size),
      width: size,
      height: size,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.accent,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.22), blurRadius: 3, offset: const Offset(0, 1))],
        ),
        child: Text(
          '$value',
          style: TextStyle(
            fontFamily: AppFonts.latin,
            fontSize: size * 0.62,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF15230B),
            height: 1.05,
          ),
        ),
      ),
    );
  }

  /// Places the chain tile by tile. Returns null when a piece cannot be placed.
  _ChainLayout? _layout(double unit, double width, bool rtl) {
    const gutter = 3.0;
    final left = gutter;
    final right = width - gutter;
    final seam = unit * 0.06;
    final placed = <_Placed>[];

    var dir = rtl ? -1 : 1;
    var laneCenter = unit * 1.7; // top margin leaves room for the open-end badge
    var cursor = dir > 0 ? left : right;
    var i = 0;
    var turns = 0;
    var turnLocked = false;
    var guard = 0;

    while (i < chain.length) {
      if (guard++ > chain.length * 6 + 400) return null;
      final tile = chain[i];
      final along = tile.isDouble ? unit : unit * 2;
      final across = tile.isDouble ? unit * 2 : unit;
      final fits = dir > 0 ? cursor + along <= right + 0.01 : cursor - along >= left - 0.01;

      if (fits || placed.isEmpty) {
        final x = dir > 0 ? cursor : cursor - along;
        placed.add(_Placed(tile, Rect.fromLTWH(x, laneCenter - across / 2, along, across), tile.isDouble));
        cursor = dir > 0 ? cursor + along + seam : cursor - along - seam;
        i++;
        continue;
      }

      // The line turns down here. A double cannot bridge a turn without landing
      // on its neighbour, so hand the turn to the piece before it when possible.
      if (tile.isDouble && placed.length >= 2 && !turnLocked) {
        turnLocked = true;
        final last = placed.removeLast();
        final lastAlong = last.tile.isDouble ? unit : unit * 2;
        cursor = dir > 0 ? cursor - lastAlong - seam : cursor + lastAlong + seam;
        i--;
        continue;
      }

      turns++;
      if (turns > maxRows) return null;
      final prev = placed.last;
      final corner = chain[i];
      final cAlong = corner.isDouble ? unit : unit * 2;
      final cAcross = corner.isDouble ? unit * 2 : unit;
      // The turn hangs off the end of the piece it turns from: it starts at that
      // piece's edge plus a hairline seam, so no pixel of one sits on the other.
      final cornerTop = prev.rect.bottom + seam;
      final cornerCenterX = dir > 0 ? prev.rect.right : prev.rect.left;
      placed.add(_Placed(
        corner,
        Rect.fromLTWH(cornerCenterX - cAcross / 2, cornerTop, cAcross, cAlong),
        !corner.isDouble,
      ));
      turnLocked = false;
      laneCenter = cornerTop + cAlong + unit * 0.5;
      dir = -dir;
      cursor = cornerCenterX + dir * (cAcross / 2 + seam);
      i++;
    }

    var maxRight = 0.0;
    var maxBottom = 0.0;
    var minLeft = double.infinity;
    for (final p in placed) {
      maxRight = p.rect.right > maxRight ? p.rect.right : maxRight;
      maxBottom = p.rect.bottom > maxBottom ? p.rect.bottom : maxBottom;
      minLeft = p.rect.left < minLeft ? p.rect.left : minLeft;
    }
    final shift = -minLeft;
    if (shift.abs() > 0.01) {
      for (var k = 0; k < placed.length; k++) {
        final p = placed[k];
        placed[k] = _Placed(p.tile, p.rect.shift(Offset(shift, 0)), p.vertical);
      }
    }
    final height = maxBottom + unit * 0.7;
    return _ChainLayout(placed, Size(maxRight + shift, height));
  }
}
