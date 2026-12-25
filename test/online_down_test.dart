import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dominoes/data/room_service.dart';
import 'package:dominoes/screens/lobby_screen.dart';
import 'package:dominoes/theme.dart';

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

Future<void> _shot(WidgetTester tester, Widget child, String path, {String lang = 'ar'}) async {
  tester.view.devicePixelRatio = 3.0;
  tester.view.physicalSize = const Size(1080, 2340);
  final key = GlobalKey();
  await tester.pumpWidget(_wrap(RepaintBoundary(key: key, child: child), lang: lang));
  await tester.pump(const Duration(milliseconds: 300));
  final dir = Directory('/downloads/domino');
  if (!dir.existsSync()) return;
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  File(path).writeAsBytesSync(bytes!);
}

OnlineRoom _roomWithServerDown() {
  final room = OnlineRoom(code: '4KQ7', myId: 'p1', myName: 'أنت');
  room.state = OnlineRoom.initialState('p1', 'أنت');
  room.state['players'] = [
    {'id': 'p1', 'name': 'أنت', 'seat': 0, 'ready': true},
    {'id': 'p2', 'name': 'أحمد', 'seat': 1, 'ready': false},
  ];
  room.serverDown = true;
  return room;
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('lobby says the online part is down · ar', (tester) async {
    await _shot(tester, LobbyScreen(demoRoom: _roomWithServerDown()), '/downloads/domino/online-down-ar.png');
  });

  testWidgets('lobby says the online part is down · en', (tester) async {
    await _shot(tester, LobbyScreen(demoRoom: _roomWithServerDown()), '/downloads/domino/online-down-en.png', lang: 'en');
  });
}
