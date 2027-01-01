import 'package:flutter/material.dart';

import '../calc/calculator_page.dart';
import '../calc/history_page.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../widgets/ad_banner.dart';
import '../widgets/ui.dart';
import 'converter_menu_page.dart';
import 'settings_page.dart';

/// The first screen: Calculator and Converter tabs.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<CalculatorPageState> _calc = GlobalKey<CalculatorPageState>();
  int _tab = 0;

  Future<void> _openHistory() async {
    final String? value = await Navigator.of(context).push<String>(MaterialPageRoute<String>(builder: (BuildContext _) => const HistoryPage()));
    if (value != null) {
      setState(() => _tab = 0);
      _calc.currentState?.insertValue(value);
    }
  }

  void _openSettings() {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (BuildContext _) => const SettingsPage()));
  }

  Widget _tabLabel(MimiColors c, String text, int index) {
    final bool on = _tab == index;
    return Tap(
      vibrate: false,
      onTap: () => setState(() => _tab = index),
      child: Container(
        margin: const EdgeInsetsDirectional.only(end: 18),
        padding: const EdgeInsets.only(bottom: 4, top: 8),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: on ? c.accent : Colors.transparent, width: 2))),
        child: Text(text, style: TextStyle(color: on ? c.text : c.muted, fontSize: 15, fontWeight: on ? FontWeight.w600 : FontWeight.w500)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 20, end: 6),
              child: Row(
                children: <Widget>[
                  _tabLabel(c, t('calculator'), 0),
                  _tabLabel(c, t('converter'), 1),
                  const Spacer(),
                  PopupMenuButton<int>(
                    icon: Icon(Icons.more_vert_rounded, color: c.text),
                    color: c.isDark ? const Color(0xFF2A2A2F) : Colors.white,
                    onSelected: (int v) => v == 0 ? _openHistory() : _openSettings(),
                    itemBuilder: (BuildContext _) => <PopupMenuEntry<int>>[
                      PopupMenuItem<int>(value: 0, child: Text(t('history'), style: TextStyle(color: c.text))),
                      PopupMenuItem<int>(value: 1, child: Text(t('settings'), style: TextStyle(color: c.text))),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: IndexedStack(
                index: _tab,
                children: <Widget>[
                  CalculatorPage(key: _calc),
                  const ConverterMenuPage(),
                ],
              ),
            ),
            const AdBanner(),
          ],
        ),
      ),
    );
  }
}
