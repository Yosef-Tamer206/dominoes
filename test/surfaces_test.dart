import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dominoes/ui/surface_preview.dart';
import 'package:dominoes/ui/surfaces.dart';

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

void main() {
  setUpAll(_loadFonts);

  for (final style in kSurfaces) {
    testWidgets('surface ${style.number}', (tester) async {
      tester.view.physicalSize = const Size(1200, 1900);
      tester.view.devicePixelRatio = 2.0;
      await tester.pumpWidget(MaterialApp(
        debugShowCheckedModeBanner: false,
        home: SurfacePreview(style: style),
      ));
      await tester.pump(const Duration(milliseconds: 400));
      await expectLater(find.byType(SurfacePreview), matchesGoldenFile('goldens/surface-${style.number}.png'));
    });
  }
}
