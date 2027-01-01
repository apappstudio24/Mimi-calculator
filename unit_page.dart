import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../data/units_data.dart';
import '../widgets/charts.dart';
import '../widgets/keyboard.dart';
import '../widgets/ui.dart';

/// Converter with three rows. Type in any row and the other two change.
class UnitPage extends StatefulWidget {
  const UnitPage({super.key, required this.categoryId});

  final String categoryId;

  @override
  State<UnitPage> createState() => _UnitPageState();
}

class _UnitPageState extends State<UnitPage> with FormMixin<UnitPage> {
  late final UnitCategory cat = kUnitCategories[widget.categoryId]!;
  late final List<int> _sel = List<int>.of(cat.defaults);
  late final List<NumController> _c = <NumController>[
    numCtl('1', negative: cat.allowNegative),
    numCtl('', negative: cat.allowNegative),
    numCtl('', negative: cat.allowNegative),
  ];
  int _source = 0;

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < 3; i++) {
      _c[i].addListener(() => _edited(i));
    }
    _recalc();
  }

  void _edited(int i) {
    if (kb.active != _c[i]) return;
    _source = i;
    _recalc();
    if (mounted) setState(() {});
  }

  UnitDef _unit(int row) => cat.units[_sel[row]];

  void _recalc() {
    final double? x = _c[_source].value;
    for (int i = 0; i < 3; i++) {
      if (i == _source) continue;
      if (x == null) {
        _c[i].clear();
      } else {
        _c[i].setNumber(_unit(i).fromBase(_unit(_source).toBase(x)));
      }
    }
  }

  Future<void> _pickUnit(int row) async {
    final int? r = await pickFromList(
      context,
      title: t('select_unit'),
      items: <String>[for (final UnitDef u in cat.units) '${u.name} (${u.symbol})'],
      selected: _sel[row],
    );
    if (r == null) return;
    setState(() {
      _sel[row] = r;
      _recalc();
    });
  }

  /// The value of the first row in the base unit, for the pictures below.
  double? get _base {
    final double? x = _c[0].value;
    return x == null ? null : _unit(0).toBase(x);
  }

  Widget _extra(BuildContext context) {
    final MimiColors c = context.mc;
    final double? b = _base;
    if (b == null || b.isNaN || b.isInfinite) return const SizedBox.shrink();
    if (cat.id == 'temperature') {
      final double celsius = b;
      return AppCard(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Thermometer(
              fraction: (celsius + 30) / 80,
              mercury: celsius > 35 ? const Color(0xFFFF5A4D) : (celsius < 5 ? const Color(0xFF4DA3FF) : c.accent),
              outline: c.muted,
            ),
            const SizedBox(width: 24),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('${formatNumber(celsius, maxDecimals: 1)} °C', style: TextStyle(color: c.text, fontSize: 22, fontWeight: FontWeight.w300)),
                Text('${formatNumber(celsius * 9 / 5 + 32, maxDecimals: 1)} °F', style: TextStyle(color: c.muted, fontSize: 15)),
                Text('${formatNumber(celsius + 273.15, maxDecimals: 1)} K', style: TextStyle(color: c.muted, fontSize: 15)),
              ],
            ),
          ],
        ),
      );
    }
    if (cat.id == 'speed') {
      final double kmh = b * 3.6;
      return AppCard(
        child: Center(
          child: Gauge(
            fraction: kmh / 240,
            color: c.accent,
            trackColor: c.line,
            textColor: c.text,
            size: 230,
            child: Column(
              children: <Widget>[
                Text(formatNumber(kmh, maxDecimals: 1), style: TextStyle(color: c.text, fontSize: 30, fontWeight: FontWeight.w300)),
                Text('km/h', style: TextStyle(color: c.muted, fontSize: 12)),
              ],
            ),
          ),
        ),
      );
    }
    if (cat.id == 'fuel') {
      final double kmpl = b;
      return AppCard(
        child: Center(
          child: Gauge(
            fraction: kmpl / 40,
            color: c.accent,
            trackColor: c.line,
            textColor: c.text,
            size: 230,
            child: Column(
              children: <Widget>[
                Text(formatNumber(kmpl, maxDecimals: 1), style: TextStyle(color: c.text, fontSize: 30, fontWeight: FontWeight.w300)),
                Text('km/L', style: TextStyle(color: c.muted, fontSize: 12)),
              ],
            ),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    return FormScaffold(
      title: t('c_${cat.id}'),
      kb: kb,
      order: _c,
      children: <Widget>[
        for (int i = 0; i < 3; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(child: NumField(controller: _c[i], kb: kb, label: _unit(i).name)),
                const SizedBox(width: 8),
                Tap(
                  onTap: () => _pickUnit(i),
                  child: Container(
                    width: 92,
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(18)),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(_unit(i).symbol, style: TextStyle(color: c.accentText, fontSize: 16, fontWeight: FontWeight.w600)),
                          ),
                        ),
                        Icon(Icons.keyboard_arrow_down_rounded, color: c.accentText, size: 18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 4),
        _extra(context),
      ],
    );
  }
}
