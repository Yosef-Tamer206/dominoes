import 'package:flutter/material.dart';
import '../theme.dart';
import '../game/engine.dart';
import 'tile_view.dart';

/// Lays the chain out like a real domino snake: tiles end to end, a new row when
/// the line runs out of width, doubles standing perpendicular, open ends marked.
class ChainBoard extends StatelessWidget {
  const ChainBoard({super.key, required this.chain, this.maxRows = 6});

  final List<Tile> chain;
  final int maxRows;

  @override
  Widget build(BuildContext context) {
    if (chain.isEmpty) {
      return Text(
        'ابدأ بأي حجر',
        style: TextStyle(fontFamily: AppFonts.body, fontSize: 13, color: AppColors.muted),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;
        var unit = 34.0;
        var rows = <List<int>>[];
        for (var u = 36.0; u >= 11; u -= 1.0) {
          rows = _split(width, u);
          unit = u;
          final needed = rows.length * u * 2 + (rows.length - 1) * u * 0.55 + u * 0.9;
          if (rows.length <= maxRows && needed <= maxHeight) break;
        }
        final double rowGap = unit * 0.55;
        return SizedBox(
          width: width,
          child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var r = 0; r < rows.length; r++) ...[
              SizedBox(
                height: unit * 2,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    for (final i in rows[r])
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: unit * 0.16),
                        child: _slot(i, unit, flip: false),
                      ),
                  ],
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

  Widget _slot(int index, double unit, {required bool flip}) {
    final tile = chain[index];
    final isLeftEnd = index == 0;
    final isRightEnd = index == chain.length - 1;
    final openValue = isLeftEnd ? chain.first.a : (isRightEnd ? chain.last.b : null);
    final body = Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        TileView(
          tile: tile,
          width: unit,
          vertical: tile.isDouble,
          flip: flip,
          skin: AppColors.tileSkin,
        ),
        if (isLeftEnd || isRightEnd)
          Positioned(
            top: -unit * 0.62,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: unit * 0.22, vertical: unit * 0.04),
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(unit * 0.3),
              ),
              child: Text(
                '$openValue',
                style: TextStyle(
                  fontFamily: AppFonts.latin,
                  fontSize: unit * 0.36,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
      ],
    );
    return body;
  }

  List<List<int>> _split(double width, double unit) {
    final rows = <List<int>>[];
    var row = <int>[];
    var used = 0.0;
    for (var i = 0; i < chain.length; i++) {
      final tile = chain[i];
      final w = tile.isDouble ? unit : unit * 2;
      final pad = unit * 0.32;
      if (row.isNotEmpty && used + w + pad > width) {
        rows.add(row);
        row = <int>[];
        used = 0;
      }
      row.add(i);
      used += w + pad;
    }
    if (row.isNotEmpty) rows.add(row);
    return rows;
  }
}
