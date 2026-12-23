import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dominoes/app.dart';
import 'package:dominoes/theme.dart';
import 'package:dominoes/screens/lobby_screen.dart';
import 'package:dominoes/data/room_service.dart';
import 'package:dominoes/screens/board_screen.dart';
import 'package:dominoes/screens/result_screen.dart';
import 'package:dominoes/game/engine.dart';

Future<void> _loadFonts() async {
  final iconFile = File('/tmp/sdk/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  if (iconFile.existsSync()) {
    final bytes = iconFile.readAsBytesSync();
    final icons = FontLoader('MaterialIcons')..addFont(Future.value(ByteData.view(bytes.buffer)));
    await icons.load();
  }
  for (final entry in {
    'Cairo': 'assets/fonts/Cairo.ttf',
    'Inter': 'assets/fonts/Inter.ttf',
  }.entries) {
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

void main() {
  setUpAll(_loadFonts);

  testWidgets('home screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    await tester.pumpWidget(const DominoApp());
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(DominoApp), matchesGoldenFile('goldens/home.png'));
  });

  testWidgets('lobby screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    final demo = OnlineRoom(code: '4KQ7', myId: 'p1', myName: 'Yousef');
    demo.state = {
      'status': 'lobby',
      'host': 'p1',
      'maxPlayers': 4,
      'teams': true,
      'players': [
        {'id': 'p1', 'name': 'Yousef', 'seat': 0, 'ready': true},
        {'id': 'p2', 'name': 'Ahmed', 'seat': 1, 'ready': true},
        {'id': 'p3', 'name': 'Osama', 'seat': 2, 'ready': false},
        {'id': 'p4', 'name': 'Hamza', 'seat': 3, 'ready': true},
      ],
      'scores': {'p1': 0},
    };
    await tester.pumpWidget(_wrap(LobbyScreen(demoRoom: demo)));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(LobbyScreen), matchesGoldenFile('goldens/lobby.png'));
  });

  testWidgets('result screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    final engine = GameEngine(players: [
      Player(name: 'Yousef', isBot: false),
      Player(name: 'Ahmed', isBot: true),
      Player(name: 'Osama', isBot: true),
    ]);
    engine.startRound();
    engine.chain
      ..clear()
      ..addAll(const [Tile(6, 6), Tile(6, 2), Tile(2, 3)]);
    engine.players[0].hand
      ..clear()
      ..add(const Tile(3, 3));
    engine.players[1].hand
      ..clear()
      ..addAll(const [Tile(0, 5), Tile(4, 6), Tile(1, 1)]);
    engine.players[2].hand
      ..clear()
      ..addAll(const [Tile(0, 2), Tile(5, 5)]);
    engine.players[0].score = 34;
    engine.players[1].score = 12;
    engine.players[2].score = 8;
    engine.current = 0;
    engine.play(const Tile(3, 3), left: false);
    await tester.pumpWidget(_wrap(ResultScreen(engine: engine, me: 0)));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(ResultScreen), matchesGoldenFile('goldens/result.png'));
  });

  testWidgets('board screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    await tester.pumpWidget(_wrap(BoardScreen.offlineDemo()));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(BoardScreen), matchesGoldenFile('goldens/board.png'));
  });
}
