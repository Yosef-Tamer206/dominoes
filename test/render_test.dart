import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dominoes/app.dart';
import 'package:dominoes/theme.dart';
import 'package:dominoes/screens/home_screen.dart';
import 'package:dominoes/screens/lobby_screen.dart';
import 'package:dominoes/screens/board_screen.dart';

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
    await tester.pumpWidget(_wrap(const LobbyScreen()));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(LobbyScreen), matchesGoldenFile('goldens/lobby.png'));
  });

  testWidgets('board screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    await tester.pumpWidget(_wrap(BoardScreen.offlineDemo()));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(find.byType(BoardScreen), matchesGoldenFile('goldens/board.png'));
  });
}
