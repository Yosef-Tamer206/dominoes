import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dominoes/theme.dart';
import 'package:dominoes/game/engine.dart';
import 'package:dominoes/ui/tile_view.dart';

Future<void> _loadFonts() async {
  for (final entry in {'Cairo': 'assets/fonts/Cairo.ttf', 'Inter': 'assets/fonts/Inter.ttf'}.entries) {
    final loader = FontLoader(entry.key);
    loader.addFont(rootBundle.load(entry.value));
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);
  testWidgets('tile strip', (tester) async {
    AppColors.applyPalette(feltPalette, texture: TableTexture.felt);
    tester.view.physicalSize = const Size(1400, 760);
    tester.view.devicePixelRatio = 2.0;
    await tester.pumpWidget(MaterialApp(
      home: Container(
        color: const Color(0xFF2E7A20),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: const [
                  TileView(tile: Tile(6, 6), width: 84, vertical: true),
                  SizedBox(width: 18),
                  TileView(tile: Tile(0, 5), width: 84),
                  SizedBox(width: 18),
                  TileView(tile: Tile(3, 1), width: 84),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: const [
                  TileView(tile: Tile(6, 0), width: 84),
                  SizedBox(width: 18),
                  TileView(tile: Tile(5, 5), width: 84),
                  SizedBox(width: 18),
                  TileView(tile: Tile(4, 2), width: 84, selected: true),
                ],
              ),
            ],
          ),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/tile-strip.png'));
  });
}
