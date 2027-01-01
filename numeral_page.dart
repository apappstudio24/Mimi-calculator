import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../widgets/ad_banner.dart';
import '../widgets/ui.dart';

class _Parsed {
  _Parsed(this.negative, this.whole, this.fraction);

  final bool negative;
  final BigInt whole;
  final double fraction;
}

_Parsed? _parse(String s, int base) {
  if (s.isEmpty || s == '-' || s == '.' || s == '-.') return null;
  bool neg = false;
  String body = s;
  if (body.startsWith('-')) {
    neg = true;
    body = body.substring(1);
  }
  final int dot = body.indexOf('.');
  final String ip = dot == -1 ? body : body.substring(0, dot);
  final String fp = dot == -1 ? '' : body.substring(dot + 1);
  BigInt whole = BigInt.zero;
  final BigInt b = BigInt.from(base);
  for (int i = 0; i < ip.length; i++) {
    final int? d = int.tryParse(ip[i], radix: 16);
    if (d == null || d >= base) return null;
    whole = whole * b + BigInt.from(d);
  }
  double frac = 0;
  double scale = 1.0 / base;
  for (int i = 0; i < fp.length; i++) {
    final int? d = int.tryParse(fp[i], radix: 16);
    if (d == null || d >= base) return null;
    frac += d * scale;
    scale /= base;
  }
  return _Parsed(neg, whole, frac);
}

String _format(_Parsed p, int base) {
  String s = p.whole.toRadixString(base).toUpperCase();
  if (p.fraction > 0) {
    double f = p.fraction;
    final StringBuffer sb = StringBuffer();
    for (int i = 0; i < 12 && f > 1e-12; i++) {
      f *= base;
      final int d = f.floor();
      sb.write(d.toRadixString(base).toUpperCase());
      f -= d;
    }
    if (sb.isNotEmpty) s = '$s.$sb';
  }
  if (p.negative && (p.whole != BigInt.zero || p.fraction > 0)) s = '-$s';
  return s;
}

/// Decimal, binary, octal and hexadecimal. Negative and decimal-point
/// numbers are supported.
class NumeralPage extends StatefulWidget {
  const NumeralPage({super.key});

  @override
  State<NumeralPage> createState() => _NumeralPageState();
}

class _NumeralPageState extends State<NumeralPage> {
  static const List<int> _bases = <int>[10, 2, 8, 16];
  static const List<String> _names = <String>['base_decimal', 'base_binary', 'base_octal', 'base_hex'];

  final List<String> _text = <String>['', '', '', ''];
  int _active = -1;

  void _recalc() {
    final _Parsed? p = _parse(_text[_active], _bases[_active]);
    for (int i = 0; i < 4; i++) {
      if (i == _active) continue;
      _text[i] = p == null ? '' : _format(p, _bases[i]);
    }
  }

  void _type(String ch) {
    if (_active < 0) return;
    setState(() {
      String s = _text[_active];
      if (ch == '⌫') {
        if (s.isNotEmpty) s = s.substring(0, s.length - 1);
      } else if (ch == 'C') {
        s = '';
      } else if (ch == '±') {
        s = s.startsWith('-') ? s.substring(1) : '-$s';
      } else if (ch == '.') {
        if (!s.contains('.')) s = s.isEmpty || s == '-' ? '${s}0.' : '$s.';
      } else {
        if (s.length < 32) s += ch;
      }
      _text[_active] = s;
      _recalc();
    });
  }

  Widget _row(MimiColors c, int i) {
    final bool on = _active == i;
    return Tap(
      vibrate: false,
      onTap: () => setState(() => _active = i),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: on ? c.accent : Colors.transparent, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('${t(_names[i])} (${_bases[i]})', style: TextStyle(color: c.muted, fontSize: 12)),
            const SizedBox(height: 2),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      _text[i].isEmpty ? '0' : _text[i],
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.fade,
                      style: TextStyle(color: _text[i].isEmpty ? c.muted.withAlpha(120) : c.text, fontSize: 26, fontWeight: FontWeight.w300),
                    ),
                  ),
                  if (on) Container(width: 2, height: 26, margin: const EdgeInsets.only(left: 2), color: c.accent),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pad(MimiColors c) {
    final int base = _bases[_active];
    final bool landscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final double h = landscape ? 30 : 42;
    Widget key(String label, {int flex = 1, Color? bg, Color? fg, bool enabled = true, VoidCallback? onTap, Widget? icon}) {
      return Expanded(
        flex: flex,
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: Tap(
            onTap: enabled ? (onTap ?? () => _type(label)) : null,
            child: Container(
              height: h,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: bg ?? (c.isDark ? const Color(0xFF1E1E22) : Colors.white), borderRadius: BorderRadius.circular(12)),
              child: icon ?? Text(label, style: TextStyle(color: (fg ?? c.text).withAlpha(enabled ? 255 : 60), fontSize: 19)),
            ),
          ),
        ),
      );
    }

    bool ok(String d) => int.parse(d, radix: 16) < base;
    final Color fn = c.isDark ? const Color(0xFF2B2B30) : const Color(0xFFE5E8EC);
    Widget digit(String d) => key(d, enabled: ok(d));
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        color: c.keyboardBg,
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(children: <Widget>[digit('A'), digit('B'), digit('C'), digit('7'), digit('8'), digit('9')]),
            Row(children: <Widget>[digit('D'), digit('E'), digit('F'), digit('4'), digit('5'), digit('6')]),
            Row(children: <Widget>[
              key('.'),
              key('±', bg: fn, fg: c.accentText),
              key('⌫', bg: fn, icon: Icon(Icons.backspace_outlined, color: c.accentText, size: 20)),
              digit('1'),
              digit('2'),
              digit('3'),
            ]),
            Row(children: <Widget>[
              key('C', flex: 2, bg: fn, fg: c.accentText),
              digit('0'),
              Expanded(flex: 3, child: Padding(
                padding: const EdgeInsets.all(3),
                child: Tap(
                  onTap: () => setState(() => _active = -1),
                  child: Container(
                    height: h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(12)),
                    child: Text(t('done'), style: TextStyle(color: c.onAccent, fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
              )),
            ]),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final bool open = _active >= 0;
    return PopScope(
      canPop: !open,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) setState(() => _active = -1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: <Widget>[
              PageHeader(title: t('c_numeral')),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Column(children: <Widget>[for (int i = 0; i < 4; i++) _row(c, i)]),
                ),
              ),
              if (open) _pad(c) else const AdBanner(),
            ],
          ),
        ),
      ),
    );
  }
}
