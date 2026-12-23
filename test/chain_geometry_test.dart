import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dominoes/theme.dart';
import 'package:dominoes/game/engine.dart';
import 'package:dominoes/screens/board_screen.dart';
import 'package:dominoes/ui/chain_board.dart';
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

/// A chain that turns again and again, with doubles landing on the turns.
List<Tile> turningChain(int count) {
  const tiles = [
    Tile(6, 6), Tile(6, 3), Tile(3, 3), Tile(3, 5), Tile(5, 5), Tile(5, 1),
    Tile(1, 1), Tile(1, 4), Tile(4, 4), Tile(4, 2), Tile(2, 2), Tile(2, 0),
    Tile(0, 0), Tile(0, 3), Tile(3, 6), Tile(6, 1), Tile(1, 5), Tile(5, 0),
    Tile(0, 6), Tile(6, 2), Tile(2, 5), Tile(5, 3), Tile(3, 4), Tile(4, 6),
    Tile(6, 5), Tile(5, 2), Tile(2, 1), Tile(1, 0),
  ];
  return tiles.take(count).toList();
}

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

double _gap(Rect a, Rect b) {
  final dx = math.max(0.0, math.max(a.left - b.right, b.left - a.right));
  final dy = math.max(0.0, math.max(a.top - b.bottom, b.top - a.bottom));
  return math.sqrt(dx * dx + dy * dy);
}

Future<List<Rect>> _boardRects(WidgetTester tester, List<Tile> chain, {double w = 300, double h = 420, String lang = 'ar'}) async {
  await tester.pumpWidget(_wrap(
    Scaffold(
      backgroundColor: AppColors.table,
      body: Center(
        child: SizedBox(width: w, height: h, child: ChainBoard(chain: chain)),
      ),
    ),
    lang: lang,
  ));
  await tester.pump(const Duration(milliseconds: 120));
  final boxes = tester.renderObjectList<RenderBox>(find.byType(TileView)).toList();
  return [for (final b in boxes) b.localToGlobal(Offset.zero) & b.size];
}

void main() {
  setUpAll(_loadFonts);

  final chains = <String, List<Tile>>{
    'turns 6': turningChain(6),
    'turns 12': turningChain(12),
    'turns 20': turningChain(20),
    'turns 28': turningChain(28),
    'snake 9': snakeChain(9),
    'snake 14': snakeChain(14),
    'snake 20': snakeChain(20),
    'snake 28': snakeChain(28),
    'pair': const [Tile(6, 6), Tile(6, 3)],
  };

  for (final entry in chains.entries) {
    for (final lang in ['ar', 'en']) {
      testWidgets('no tile overlaps another · ${entry.key} · $lang', (tester) async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 3.0;
        final rects = await _boardRects(tester, entry.value, lang: lang);
        expect(rects.length, entry.value.length, reason: 'every tile is placed');
        for (var i = 0; i < rects.length; i++) {
          for (var j = i + 1; j < rects.length; j++) {
            expect(
              rects[i].overlaps(rects[j]),
              isFalse,
              reason: 'tile $i ${rects[i]} overlaps tile $j ${rects[j]}',
            );
          }
        }
      });
    }
  }

  // A narrow board forces rows of a single tile, so two turns meet directly.
  for (final width in [140.0, 200.0]) {
    for (final entry in chains.entries) {
      testWidgets('no tile overlaps another · ${entry.key} · ${width.toInt()}dp', (tester) async {
        tester.view.physicalSize = const Size(1080, 2340);
        tester.view.devicePixelRatio = 3.0;
        final rects = await _boardRects(tester, entry.value, w: width, h: 600);
        expect(rects.length, entry.value.length);
        for (var i = 0; i < rects.length; i++) {
          for (var j = i + 1; j < rects.length; j++) {
            expect(
              rects[i].overlaps(rects[j]),
              isFalse,
              reason: 'tile $i ${rects[i]} overlaps tile $j ${rects[j]} at ${width.toInt()}dp',
            );
          }
        }
      });
    }
  }

  for (final entry in chains.entries) {
    testWidgets('neighbours stay joined · ${entry.key}', (tester) async {
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3.0;
      final rects = await _boardRects(tester, entry.value);
      for (var i = 0; i + 1 < rects.length; i++) {
        final unit = math.min(rects[i].shortestSide, rects[i + 1].shortestSide);
        final gap = _gap(rects[i], rects[i + 1]);
        expect(gap, lessThan(unit * 0.2), reason: 'tiles $i and ${i + 1} drifted apart by $gap');
      }
    });
  }

  testWidgets('every tile keeps the 2:1 face', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    final rects = await _boardRects(tester, turningChain(20));
    for (final r in rects) {
      final ratio = r.longestSide / r.shortestSide;
      expect(ratio, closeTo(2.0, 0.02), reason: 'tile $r is not 2:1');
    }
  });

  for (final width in [360.0, 320.0]) {
    testWidgets('four player header fits at ${width.toInt()}dp', (tester) async {
      tester.view.physicalSize = Size(width * 3, 640 * 3);
      tester.view.devicePixelRatio = 3.0;
      await tester.pumpWidget(_wrap(boardWith(turningChain(12))));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      final texts = tester.renderObjectList<RenderBox>(find.byType(RichText)).toList();
      for (final b in texts) {
        final r = b.localToGlobal(Offset.zero) & b.size;
        expect(r.left, greaterThanOrEqualTo(-0.5), reason: 'text clipped on the left: $r');
        expect(r.right, lessThanOrEqualTo(width + 0.5), reason: 'text runs past the right edge: $r');
      }
    });
  }

  testWidgets('board with turns in every direction · ar', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    await tester.pumpWidget(_wrap(boardWith(turningChain(24))));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(BoardScreen), matchesGoldenFile('goldens/board-turns.png'));
  });

  testWidgets('board with turns in every direction · en', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    await tester.pumpWidget(_wrap(boardWith(turningChain(24), name: 'Yousef'), lang: 'en'));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(BoardScreen), matchesGoldenFile('goldens/board-turns-ltr.png'));
  });

  testWidgets('four players at 360dp', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3.0;
    await tester.pumpWidget(_wrap(boardWith(turningChain(16))));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(BoardScreen), matchesGoldenFile('goldens/board-4p-360.png'));
  });

  testWidgets('four players at 320dp', (tester) async {
    tester.view.physicalSize = const Size(960, 1920);
    tester.view.devicePixelRatio = 3.0;
    await tester.pumpWidget(_wrap(boardWith(turningChain(16))));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(BoardScreen), matchesGoldenFile('goldens/board-4p-320.png'));
  });
}
