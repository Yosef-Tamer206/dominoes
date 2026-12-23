import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dominoes/theme.dart';
import 'package:dominoes/screens/setup_screen.dart';
import 'package:dominoes/screens/lobby_screen.dart';
import 'package:dominoes/data/room_service.dart';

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

Widget _wrap(Widget child) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme('ar'),
      home: child,
      builder: (context, c) => Directionality(textDirection: TextDirection.rtl, child: c ?? const SizedBox.shrink()),
    );

void main() {
  setUpAll(_loadFonts);

  testWidgets('setup screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    await tester.pumpWidget(_wrap(const SetupScreen()));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(SetupScreen), matchesGoldenFile('goldens/setup.png'));
  });

  testWidgets('lobby with rules', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    final demo = OnlineRoom(code: 'K7QM', myId: 'p1', myName: 'Yousef');
    demo.state = {
      'status': 'lobby',
      'host': 'p1',
      'maxPlayers': 4,
      'teams': true,
      'mode': 'block',
      'players': [
        {'id': 'p1', 'name': 'Yousef', 'seat': 0, 'ready': true},
        {'id': 'p2', 'name': 'Ahmed', 'seat': 1, 'ready': true},
        {'id': 'p3', 'name': 'Osama', 'seat': 2, 'ready': false},
      ],
      'scores': {'p1': 0},
    };
    await tester.pumpWidget(_wrap(LobbyScreen(demoRoom: demo)));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(LobbyScreen), matchesGoldenFile('goldens/lobby-rules.png'));
  });

  testWidgets('lobby as guest', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    final demo = OnlineRoom(code: 'K7QM', myId: 'p2', myName: 'Ahmed');
    demo.state = {
      'status': 'lobby',
      'host': 'p1',
      'maxPlayers': 4,
      'teams': true,
      'mode': 'block',
      'players': [
        {'id': 'p1', 'name': 'Yousef', 'seat': 0, 'ready': true},
        {'id': 'p2', 'name': 'Ahmed', 'seat': 1, 'ready': true},
        {'id': 'p3', 'name': 'Osama', 'seat': 2, 'ready': false},
      ],
      'scores': {'p1': 0},
    };
    await tester.pumpWidget(_wrap(LobbyScreen(demoRoom: demo)));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(LobbyScreen), matchesGoldenFile('goldens/lobby-guest.png'));
  });
}
