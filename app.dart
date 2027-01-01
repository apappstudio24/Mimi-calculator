import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/links.dart';
import 'core/settings.dart';
import 'core/theme.dart';
import 'pages/home_page.dart';

class MimiApp extends StatelessWidget {
  const MimiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (BuildContext context, Widget? _) {
        return MaterialApp(
          title: kAppName,
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light, settings.accent),
          darkTheme: buildTheme(Brightness.dark, settings.accent),
          themeMode: settings.themeMode,
          home: const HomePage(),
          builder: (BuildContext context, Widget? child) {
            final bool dark = Theme.of(context).brightness == Brightness.dark;
            return Directionality(
              textDirection: settings.language == 'ar' ? TextDirection.rtl : TextDirection.ltr,
              child: AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: dark ? Colors.black : Colors.white,
                  statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
                  systemNavigationBarIconBrightness: dark ? Brightness.light : Brightness.dark,
                ),
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
        );
      },
    );
  }
}
