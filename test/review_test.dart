import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dominoes/theme.dart';
import 'package:dominoes/game/engine.dart';
import 'package:dominoes/screens/board_screen.dart';
import 'package:dominoes/ui/tile_view.dart';

Future<void> _loadFonts() async {
  final iconFile = File('/tmp/sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (iconFile.existsSync()) {
    final bytes = iconFile.readAsBytesSync();
    final icons = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(bytes.buffer)));
    await icons.load();
  }
  for (final entry in {'Cairo': 'assets/fonts/Cairo.ttf', 'Inter': 'assets/fonts/Inter.ttf'}.entries) {
    final loader = FontLoader(entry.key);
    loader.addFont(rootBundle.load(entry.value));
    await loader.load();
  }
}

Widget _wrap(Widget child, {String lang = 'ar'}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(lang),
      home: child,
      builder: (context, c) => Directionality(
        textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: c ?? const SizedBox.shrink(),
      ),
    );

List<Tile> snakeChain(int count) {
  final set = fullSet()..removeWhere((t) => t.a == 6 && t.b == 6);
  final chain = <Tile>[const Tile(6, 6)];
  var right = 6;
  while (chain.length < count && set.isNotEmpty) {
    final idx = set.indexWhere((t) => t.a == right || t.b == right);
    if (idx < 0) break;
    final t = set.removeAt(idx);
    chain.add(t.a == right ? t : Tile(t.b, t.a));
    right = chain.last.b;
  }
  while (chain.length < count && set.isNotEmpty) {
    chain.add(set.removeAt(0));
  }
  return chain;
}

BoardScreen boardWith(List<Tile> chain, {int players = 4, String name = 'أنت'}) {
  final list = <Player>[
    Player(name: name, isBot: false, team: 1),
    Player(name: 'أحمد', isBot: true, team: 2),
    Player(name: 'أسامة', isBot: true, team: 1),
    Player(name: 'حمزة', isBot: true, team: 2),
  ].take(players).toList();
  final engine = GameEngine(players: list, targetScore: 100);
  engine.startRound();
  engine.chain
    ..clear()
    ..addAll(chain);
  engine.players[0].hand
    ..clear()
    ..addAll(const [Tile(2, 6), Tile(2, 2), Tile(0, 6), Tile(1, 1), Tile(3, 6), Tile(5, 5), Tile(4, 1)]);
  if (list.length > 1) engine.players[1].hand..clear()..addAll(const [Tile(0, 0), Tile(0, 3), Tile(2, 5)]);
  if (list.length > 2) engine.players[2].hand..clear()..addAll(const [Tile(0, 1), Tile(0, 4)]);
  if (list.length > 3) engine.players[3].hand..clear()..addAll(const [Tile(0, 2), Tile(1, 6), Tile(2, 3)]);
  engine.boneyard
    ..clear()
    ..addAll(const [Tile(0, 5), Tile(1, 2), Tile(2, 4), Tile(3, 3), Tile(0, 6), Tile(1, 5)]);
  engine.current = 0;
  return BoardScreen(engine: engine);
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('pip grid', (tester) async {
    tester.view.physicalSize = const Size(1080, 1500);
    tester.view.devicePixelRatio = 3.0;
    final tiles = fullSet();
    await tester.pumpWidget(_wrap(Scaffold(
      backgroundColor: AppColors.table,
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final t in tiles) TileView(tile: t, width: 40, vertical: true),
          ],
        ),
      ),
    )));
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(find.byType(Scaffold), matchesGoldenFile('goldens/review-pips.png'));
  });

  for (final n in [1, 2, 3, 5, 9, 14, 20, 28]) {
    testWidgets('chain $n', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      await tester.pumpWidget(_wrap(boardWith(snakeChain(n))));
      await tester.pump(const Duration(milliseconds: 300));
      await expectLater(find.byType(BoardScreen), matchesGoldenFile('goldens/review-chain-$n.png'));
    });
  }

  testWidgets('chain 28 ltr', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    await tester.pumpWidget(_wrap(boardWith(snakeChain(28), name: 'Yousef'), lang: 'en'));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(BoardScreen), matchesGoldenFile('goldens/review-chain-28-ltr.png'));
  });

  testWidgets('chain 2 players', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    await tester.pumpWidget(_wrap(boardWith(snakeChain(12), players: 2)));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(BoardScreen), matchesGoldenFile('goldens/review-chain-2p.png'));
  });

  testWidgets('chain 3 players', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    await tester.pumpWidget(_wrap(boardWith(snakeChain(12), players: 3)));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(BoardScreen), matchesGoldenFile('goldens/review-chain-3p.png'));
  });
}
