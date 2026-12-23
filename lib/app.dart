import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'i18n.dart';
import 'theme.dart';
import 'screens/home_screen.dart';

final ValueNotifier<String> appLang = ValueNotifier<String>('ar');

class DominoApp extends StatelessWidget {
  const DominoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLang,
      builder: (context, lang, _) {
        S.lang = lang;
        return MaterialApp(
          title: 'Dominoes',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(lang),
          locale: Locale(lang),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          builder: (context, child) => Directionality(
            textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
            child: ColoredBox(
              color: const Color(0xFF05070A),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: ClipRect(child: child ?? const SizedBox.shrink()),
                ),
              ),
            ),
          ),
          home: const HomeScreen(),
        );
      },
    );
  }
}
