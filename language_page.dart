import 'package:flutter/material.dart';

import '../core/settings.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final List<MapEntry<String, String>> items = kLanguages.entries.toList();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            PageHeader(title: t('language')),
            Expanded(
              child: ListenableBuilder(
                listenable: settings,
                builder: (BuildContext context, Widget? _) {
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (BuildContext context, int i) {
                      final bool on = settings.language == items[i].key;
                      return Tap(
                        onTap: () {
                          settings.language = items[i].key;
                          Navigator.of(context).pop();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
                          child: Row(
                            children: <Widget>[
                              Expanded(child: Text(items[i].value, style: TextStyle(color: c.text, fontSize: 17, fontWeight: on ? FontWeight.w600 : FontWeight.w400))),
                              if (on) Icon(Icons.check_rounded, color: c.accentText),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
