import 'package:flutter/material.dart';
import '../theme.dart';
import '../game/engine.dart';
import 'tile_view.dart';

/// Lays the chain out the way pieces sit on a real table: tiles flush end to end
/// inside a row (a hairline seam, never a gap), a new row when the line runs out
/// of width, doubles standing across the line, and both open ends marked.
class ChainBoard extends StatelessWidget {
  const ChainBoard({super.key, required this.chain, this.maxRows = 6});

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
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;
        var unit = 40.0;
        var rows = <List<int>>[];
        var rowGap = unit * 0.2;
        for (var u = 46.0; u >= 10.0; u -= 0.5) {
          unit = u;
          rowGap = u * 0.2;
          rows = _split(maxWidth - u * 1.3, u);
          final needed = rows.length * (u * 2) + (rows.length - 1) * rowGap;
          if (rows.length <= maxRows && needed <= maxHeight) break;
        }
        final band = unit * 2;
        final seam = unit * 0.055;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        return SizedBox(
          width: maxWidth,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var r = 0; r < rows.length; r++) ...[
                SizedBox(
                  height: band,
                  child: Directionality(
                    // Serpentine: each row starts where the row above ended, so
                    // the chain reads as one continuous line.
                    textDirection: (rtl ? r.isEven : r.isOdd) ? TextDirection.rtl : TextDirection.ltr,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        if (r == 0) ...[
                          _openEnd(chain.first.a, unit),
                          SizedBox(width: unit * 0.2),
                        ],
                        for (final i in rows[r]) ...[
                          TileView(
                            tile: chain[i],
                            width: unit,
                            vertical: chain[i].isDouble,
                            skin: AppColors.tileSkin,
                          ),
                          if (i != chain.length - 1) SizedBox(width: seam),
                        ],
                        if (r == rows.length - 1) ...[
                          SizedBox(width: unit * 0.2),
                          _openEnd(chain.last.b, unit),
                        ],
                      ],
                    ),
                  ),
                ),
                if (r != rows.length - 1) SizedBox(height: rowGap),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _openEnd(int value, double unit) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: unit * 0.19, vertical: unit * 0.07),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(unit * 0.36),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.20), blurRadius: 3, offset: const Offset(0, 1))],
      ),
      child: Text(
        '$value',
        style: TextStyle(
          fontFamily: AppFonts.latin,
          fontSize: unit * 0.34,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF15230B),
          height: 1.05,
        ),
      ),
    );
  }

  List<List<int>> _split(double width, double unit) {
    final rows = <List<int>>[];
    var row = <int>[];
    var used = 0.0;
    for (var i = 0; i < chain.length; i++) {
      final w = chain[i].isDouble ? unit : unit * 2;
      if (row.isNotEmpty && used + w > width) {
        rows.add(row);
        row = <int>[];
        used = 0;
      }
      row.add(i);
      used += w;
    }
    if (row.isNotEmpty) rows.add(row);
    return rows;
  }
}
