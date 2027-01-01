import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/currency_service.dart';
import '../core/format.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../data/currency_data.dart';
import '../widgets/keyboard.dart';
import '../widgets/ui.dart';

class CurrencyPage extends StatefulWidget {
  const CurrencyPage({super.key});

  @override
  State<CurrencyPage> createState() => _CurrencyPageState();
}

class _CurrencyPageState extends State<CurrencyPage> with FormMixin<CurrencyPage>, SingleTickerProviderStateMixin {
  late final NumController _a = numCtl('1', decimals: 4);
  late final NumController _b = numCtl('', decimals: 4);
  late final AnimationController _float = AnimationController(vsync: this, duration: const Duration(seconds: 6))..repeat();
  String _from = 'USD';
  String _to = 'INR';
  int _source = 0;
  double _turns = 0;

  @override
  void initState() {
    super.initState();
    _a.addListener(() => _edited(0));
    _b.addListener(() => _edited(1));
    currencyService.addListener(_ratesChanged);
    currencyService.refresh();
    _recalc();
  }

  @override
  void dispose() {
    currencyService.removeListener(_ratesChanged);
    _float.dispose();
    super.dispose();
  }

  void _ratesChanged() {
    if (!mounted) return;
    setState(_recalc);
  }

  void _edited(int i) {
    if (kb.active != (i == 0 ? _a : _b)) return;
    _source = i;
    _recalc();
    if (mounted) setState(() {});
  }

  void _recalc() {
    final NumController src = _source == 0 ? _a : _b;
    final NumController dst = _source == 0 ? _b : _a;
    final String from = _source == 0 ? _from : _to;
    final String to = _source == 0 ? _to : _from;
    final double? x = src.value;
    if (x == null) {
      dst.clear();
    } else {
      dst.setNumber(currencyService.convert(x, from, to));
    }
  }

  Future<void> _pick(bool first) async {
    final List<String> codes = currencyService.codes;
    final int? r = await pickFromList(
      context,
      title: t('select_currency'),
      items: <String>[for (final String c in codes) c],
      subtitles: <String>[for (final String c in codes) kCurrencyNames[c] ?? c],
      selected: codes.indexOf(first ? _from : _to),
    );
    if (r == null) return;
    setState(() {
      if (first) {
        _from = codes[r];
      } else {
        _to = codes[r];
      }
      _recalc();
    });
  }

  void _swap() {
    setState(() {
      final String f = _from;
      _from = _to;
      _to = f;
      _turns += 0.5;
      _recalc();
    });
  }

  String _dateText(DateTime d) {
    const List<String> m = <String>['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final int h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return '${d.day} ${m[d.month - 1]} ${d.year}, $h:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  Widget _codeButton(MimiColors c, String code, VoidCallback onTap) {
    return Tap(
      onTap: onTap,
      child: Container(
        width: 92,
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(18)),
        alignment: Alignment.center,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(code, style: TextStyle(color: c.accentText, fontSize: 17, fontWeight: FontWeight.w600)),
            Icon(Icons.keyboard_arrow_down_rounded, color: c.accentText, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _floating(MimiColors c) {
    const List<String> symbols = <String>['₹', r'$', '€', '£', '¥', '₩'];
    return SizedBox(
      height: 150,
      child: AnimatedBuilder(
        animation: _float,
        builder: (BuildContext context, Widget? _) {
          return LayoutBuilder(
            builder: (BuildContext context, BoxConstraints box) {
              final double w = box.maxWidth;
              final List<Widget> kids = <Widget>[];
              for (int i = 0; i < symbols.length; i++) {
                final double phase = i * 1.05;
                final double dx = math.sin(_float.value * math.pi * 2 + phase) * 10;
                final double dy = math.cos(_float.value * math.pi * 2 + phase * 1.3) * 12;
                final double x = w * (0.08 + 0.17 * i);
                final double y = 14 + (i.isEven ? 8 : 70).toDouble();
                kids.add(Positioned(
                  left: x + dx,
                  top: y + dy,
                  child: Text(symbols[i], style: TextStyle(color: c.accent.withAlpha(c.isDark ? 90 : 120), fontSize: 30 + (i % 3) * 8.0, fontWeight: FontWeight.w300)),
                ));
              }
              final double rate = currencyService.convert(1, _from, _to);
              kids.add(Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text('$_from ⇄ $_to', style: TextStyle(color: c.accentText, fontSize: 28, fontWeight: FontWeight.w300)),
                    const SizedBox(height: 4),
                    Text('1 $_from = ${formatNumber(rate, maxDecimals: 4)} $_to', style: TextStyle(color: c.muted, fontSize: 13)),
                  ],
                ),
              ));
              return Stack(children: kids);
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final CurrencyService s = currencyService;
    String note;
    Color dot;
    if (s.live) {
      note = '${t('rates_updated')}: ${_dateText(s.updated ?? DateTime.now())}';
      dot = const Color(0xFF2ECC71);
    } else if (s.hasSavedRates) {
      note = '${t('offline_saved')}: ${_dateText(s.updated!)}';
      dot = const Color(0xFFFFB020);
    } else {
      note = t('offline_builtin');
      dot = const Color(0xFFFFB020);
    }
    return FormScaffold(
      title: t('c_currency'),
      kb: kb,
      order: <NumController>[_a, _b],
      headerActions: <Widget>[
        Tap(
          onTap: () => s.refresh(force: true),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: s.loading
                ? SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: c.accent))
                : Icon(Icons.refresh_rounded, color: c.accentText, size: 22),
          ),
        ),
      ],
      children: <Widget>[
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(child: NumField(controller: _a, kb: kb, label: kCurrencyNames[_from] ?? _from)),
              const SizedBox(width: 8),
              _codeButton(c, _from, () => _pick(true)),
            ],
          ),
        ),
        Center(
          child: Tap(
            onTap: _swap,
            child: AnimatedRotation(
              turns: _turns,
              duration: const Duration(milliseconds: 300),
              child: Container(
                width: 44,
                height: 44,
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle),
                child: Icon(Icons.swap_vert_rounded, color: c.onAccent),
              ),
            ),
          ),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Expanded(child: NumField(controller: _b, kb: kb, label: kCurrencyNames[_to] ?? _to)),
              const SizedBox(width: 8),
              _codeButton(c, _to, () => _pick(false)),
            ],
          ),
        ),
        _floating(c),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(width: 8, height: 8, margin: const EdgeInsetsDirectional.only(end: 8), decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
            Flexible(child: Text(note, textAlign: TextAlign.center, style: TextStyle(color: c.muted, fontSize: 12))),
          ],
        ),
      ],
    );
  }
}
