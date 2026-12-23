import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dominoes/theme.dart';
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
    'Amiri': 'assets/fonts/Amiri.ttf',
    'Playfair': 'assets/fonts/Playfair.ttf',
  }.entries) {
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

  testWidgets('board mid-game', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    await tester.pumpWidget(_wrap(BoardScreen.offlineDemo()));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(BoardScreen), matchesGoldenFile('goldens/board-current.png'));
  });

  testWidgets('board long chain', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    await tester.pumpWidget(_wrap(BoardScreen.offlineDemo(longChain: true)));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(BoardScreen), matchesGoldenFile('goldens/board-long.png'));
  });
}
