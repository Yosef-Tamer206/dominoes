import 'package:flutter/material.dart';
import '../game/engine.dart';
import 'tile_view.dart';

/// The player's tiles, scaled to fit every tile on screen - never clipped.
class HandRow extends StatelessWidget {
  const HandRow({super.key, required this.tiles, required this.selected, required this.canPlay, required this.onTap});

  final List<Tile> tiles;
  final Tile? selected;
  final bool Function(Tile) canPlay;
  final void Function(Tile) onTap;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final n = tiles.isEmpty ? 1 : tiles.length;
        const gap = 10.0;
        final available = constraints.maxWidth - 36 - (n - 1) * gap;
        final unit = (available / n).clamp(18.0, 52.0);
        return SizedBox(
          height: unit * 2 + 30,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final tile in tiles)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: gap / 2),
                    child: GestureDetector(
                      onTap: canPlay(tile) ? () => onTap(tile) : null,
                      child: TileView(
                        tile: tile,
                        width: unit,
                        vertical: true,
                        dim: !canPlay(tile),
                        selected: selected == tile,
                        playable: canPlay(tile),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
