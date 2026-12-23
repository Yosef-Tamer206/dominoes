import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dominoes/theme.dart';
import 'package:dominoes/ui/design_board.dart';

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

void main() {
  setUpAll(_loadFonts);

  testWidgets('direction 1 - club', (tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(const DesignBoard(
      direction: DesignDirection.club,
      number: '1',
      title: 'كلوب دافئ',
      subtitle: 'جوخ أخضر عميق، كريمي وذهبي، وعناوين بخط سيريف.',
      tileNote: 'حجر عاجي ٢:١، حواف مشطوفة، نقط محفورة بحجم واحد وهوامش متساوية، فاصل واضح، ظل دافي، والاختيار بيرفع الحجر مش بينوّر.',
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(DesignBoard), matchesGoldenFile('goldens/design-1-club.png'));
  });

  testWidgets('direction 2 - light', (tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(const DesignBoard(
      direction: DesignDirection.light,
      number: '2',
      title: 'ورق فاتح',
      subtitle: 'أوف-وايت نظيف، حبر فحمي، ولمسة لون واحدة.',
      tileNote: 'حجر أبيض ٢:١، حواف نضيفة، نقط مطبوعة بحجم واحد، فاصل شعري، ظل خفيف، والاختيار بيرفع الحجر لفوق.',
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(DesignBoard), matchesGoldenFile('goldens/design-2-light.png'));
  });

  testWidgets('direction 3 - bold', (tester) async {
    tester.view.physicalSize = const Size(1700, 1000);
    tester.view.devicePixelRatio = 1.0;
    await tester.pumpWidget(const DesignBoard(
      direction: DesignDirection.bold,
      number: '3',
      title: 'تدرّج جسور',
      subtitle: 'كحلي إلى بنفسجي، كروت زجاجية، ولمسة بنفسجية قوية.',
      tileNote: 'حجر بنفسجي ٢:١، حد بنفسجي لامع، نقط فاتحة متوهجة بحجم واحد، فاصل خفيف، ظل عميق، والاختيار بيرفع الحجر.',
    ));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byType(DesignBoard), matchesGoldenFile('goldens/design-3-bold.png'));
  });
}
