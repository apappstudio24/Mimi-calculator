import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../widgets/composite.dart';
import '../widgets/keyboard.dart';
import '../widgets/ui.dart';

class _Table {
  const _Table(this.headers, this.rows);

  final List<String> headers;
  final List<List<String>> rows;
}

const _Table _menShoes = _Table(
  <String>['US', 'UK / India', 'EU', 'cm'],
  <List<String>>[
    <String>['6', '5', '38.5', '24'],
    <String>['7', '6', '40', '25'],
    <String>['8', '7', '41', '26'],
    <String>['9', '8', '42.5', '27'],
    <String>['10', '9', '44', '28'],
    <String>['11', '10', '45', '29'],
    <String>['12', '11', '46', '30'],
    <String>['13', '12', '47.5', '31'],
  ],
);

const _Table _womenShoes = _Table(
  <String>['US', 'UK / India', 'EU', 'cm'],
  <List<String>>[
    <String>['5', '2.5', '35.5', '22'],
    <String>['6', '3.5', '36.5', '23'],
    <String>['7', '4.5', '38', '24'],
    <String>['8', '5.5', '39', '25'],
    <String>['9', '6.5', '40.5', '26'],
    <String>['10', '7.5', '42', '27'],
    <String>['11', '8.5', '43', '28'],
    <String>['12', '9.5', '44.5', '29'],
  ],
);

const _Table _clothes = _Table(
  <String>['Size', 'Chest (in)', 'Chest (cm)'],
  <List<String>>[
    <String>['XS', '32–34', '81–86'],
    <String>['S', '35–37', '89–94'],
    <String>['M', '38–40', '97–102'],
    <String>['L', '41–43', '104–109'],
    <String>['XL', '44–46', '112–117'],
    <String>['XXL', '47–49', '119–124'],
    <String>['3XL', '50–52', '127–132'],
  ],
);

/// Shoe and clothing size chart. Touch a row to see it in all systems.
class SizePage extends StatefulWidget {
  const SizePage({super.key});

  @override
  State<SizePage> createState() => _SizePageState();
}

class _SizePageState extends State<SizePage> with FormMixin<SizePage> {
  int _kind = 0;
  int _row = 2;

  _Table get _table => _kind == 0 ? _menShoes : (_kind == 1 ? _womenShoes : _clothes);

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final _Table tb = _table;
    final int row = _row < tb.rows.length ? _row : 0;
    final List<String> sel = tb.rows[row];
    return FormScaffold(
      title: t('c_size'),
      kb: kb,
      order: const <NumController>[],
      children: <Widget>[
        ChipsRow(
          labels: const <String>['size_men_shoes', 'size_women_shoes', 'size_clothes'],
          selected: _kind,
          onChanged: (int i) => setState(() {
            _kind = i;
            _row = 2;
          }),
        ),
        AppCard(
          color: c.accent.withAlpha(c.isDark ? 40 : 30),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              for (int i = 0; i < tb.headers.length; i++)
                Column(
                  children: <Widget>[
                    Text(tb.headers[i], style: TextStyle(color: c.muted, fontSize: 12)),
                    const SizedBox(height: 4),
                    Text(sel[i], style: TextStyle(color: c.accentText, fontSize: 24, fontWeight: FontWeight.w400)),
                  ],
                ),
            ],
          ),
        ),
        AppCard(
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
          child: ExpandTable(
            headers: tb.headers,
            flex: List<int>.filled(tb.headers.length, 1),
            rows: <TableRowData>[for (final List<String> r in tb.rows) TableRowData(r)],
            onSelect: (int i) => setState(() => _row = i),
            selected: row,
          ),
        ),
        Disclaimer(text: t('size_note')),
      ],
    );
  }
}
