import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dominoes/theme.dart';
import 'package:dominoes/game/engine.dart';
import 'package:dominoes/ui/tile_view.dart';

Future<void> _loadFonts() async {
  for (final entry in {
    'Cairo': 'assets/fonts/Cairo.ttf',
    'Inter': 'assets/fonts/Inter.ttf',
  }.entries) {
    final loader = FontLoader(entry.key);
    loader.addFont(rootBundle.load(entry.value));
    await loader.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('tile against the reference', (tester) async {
    tester.view.physicalSize = const Size(462, 924);
    tester.view.devicePixelRatio = 3.0;
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: AppColors.table,
        body: Center(
          child: TileView(tile: const Tile(2, 1), width: 154, vertical: true),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(find.byType(Scaffold), matchesGoldenFile('goldens/tile-compare.png'));
  });
}
