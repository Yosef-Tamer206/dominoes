import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dominoes/theme.dart';
import 'package:dominoes/game/engine.dart';
import 'package:dominoes/screens/board_screen.dart';
import 'package:dominoes/ui/chain_board.dart';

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

List<Tile> turningChain(int count) {
  const tiles = [
    Tile(6, 6), Tile(6, 3), Tile(3, 3), Tile(3, 5), Tile(5, 5), Tile(5, 1),
    Tile(1, 1), Tile(1, 4), Tile(4, 4), Tile(4, 2), Tile(2, 2), Tile(2, 0),
    Tile(0, 0), Tile(0, 3), Tile(3, 6), Tile(6, 1), Tile(1, 5), Tile(5, 0),
    Tile(0, 6), Tile(6, 2), Tile(2, 5), Tile(5, 3), Tile(3, 4), Tile(4, 6),
  ];
  return tiles.take(count).toList();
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
  engine.players[1].hand
    ..clear()
    ..addAll(const [Tile(0, 0), Tile(0, 3), Tile(2, 5)]);
  engine.players[2].hand
    ..clear()
    ..addAll(const [Tile(0, 1), Tile(0, 4)]);
  engine.players[3].hand
    ..clear()
    ..addAll(const [Tile(0, 2), Tile(1, 6), Tile(2, 3)]);
  engine.boneyard
    ..clear()
    ..addAll(const [Tile(0, 5), Tile(1, 2), Tile(2, 4), Tile(3, 3), Tile(0, 6), Tile(1, 5)]);
  engine.current = 0;
  return BoardScreen(engine: engine);
}

Future<void> _shot(WidgetTester tester, Widget child, String path,
    {Size logical = const Size(360, 780), String lang = 'ar'}) async {
  tester.view.devicePixelRatio = 3.0;
  tester.view.physicalSize = Size(logical.width * 3, logical.height * 3);
  final key = GlobalKey();
  await tester.pumpWidget(_wrap(
    RepaintBoundary(key: key, child: child),
    lang: lang,
  ));
  await tester.pump(const Duration(milliseconds: 300));
  final dir = Directory('/downloads/domino');
  if (!dir.existsSync()) {
    // Local render helper only; nothing to write outside this machine.
    return;
  }
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  File(path).writeAsBytesSync(bytes!);
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('hires board ar', (tester) async {
    await _shot(tester, boardWith(turningChain(24)), '/downloads/domino/hires-board-ar.png');
  });

  testWidgets('hires board en', (tester) async {
    await _shot(tester, boardWith(turningChain(24), name: 'Yousef'), '/downloads/domino/hires-board-en.png', lang: 'en');
  });

  testWidgets('hires board 360 four players', (tester) async {
    await _shot(tester, boardWith(turningChain(16)), '/downloads/domino/hires-4p-360.png',
        logical: const Size(360, 640));
  });

  testWidgets('hires board 320 four players', (tester) async {
    await _shot(tester, boardWith(turningChain(16)), '/downloads/domino/hires-4p-320.png',
        logical: const Size(320, 640));
  });

  testWidgets('hires narrow chain', (tester) async {
    await _shot(
      tester,
      Scaffold(
        backgroundColor: AppColors.table,
        body: Center(
          child: SizedBox(width: 150, height: 620, child: ChainBoard(chain: turningChain(9))),
        ),
      ),
      '/downloads/domino/hires-narrow.png',
    );
  });

  testWidgets('hires chain only', (tester) async {
    await _shot(
      tester,
      Scaffold(
        backgroundColor: AppColors.table,
        body: Center(
          child: SizedBox(width: 328, height: 460, child: ChainBoard(chain: turningChain(24))),
        ),
      ),
      '/downloads/domino/hires-chain.png',
    );
  });
}
