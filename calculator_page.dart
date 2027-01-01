import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/format.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'engine.dart';
import 'history_store.dart';

enum _Kind { digit, top, op, eq }

class _K {
  const _K(this.label, this.kind, {this.icon});

  final String label;
  final _Kind kind;
  final IconData? icon;
}

/// The calculator tab: standard keys, scientific keys and the screen.
class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => CalculatorPageState();
}

class CalculatorPageState extends State<CalculatorPage> {
  String _expr = '';
  bool _evaluated = false;
  bool _error = false;
  String _resultText = '';
  String _resultPlain = '';
  String _shownExpr = '';
  bool _sci = false;
  bool _degrees = true;

  static const List<List<_K>> _std = <List<_K>>[
    <_K>[_K('C', _Kind.top), _K('⌫', _Kind.top, icon: Icons.backspace_outlined), _K('%', _Kind.top), _K('÷', _Kind.op)],
    <_K>[_K('7', _Kind.digit), _K('8', _Kind.digit), _K('9', _Kind.digit), _K('×', _Kind.op)],
    <_K>[_K('4', _Kind.digit), _K('5', _Kind.digit), _K('6', _Kind.digit), _K('−', _Kind.op)],
    <_K>[_K('1', _Kind.digit), _K('2', _Kind.digit), _K('3', _Kind.digit), _K('+', _Kind.op)],
    <_K>[_K('Sci', _Kind.top), _K('0', _Kind.digit), _K('.', _Kind.digit), _K('=', _Kind.eq)],
  ];

  static const List<List<String>> _sciRows = <List<String>>[
    <String>['sin', 'cos', 'tan', 'ln', 'log'],
    <String>['asin', 'acos', 'atan', 'eˣ', '10ˣ'],
    <String>['√', 'x²', 'xʸ', 'x!', '1/x'],
    <String>['π', 'e', '(', ')', 'Rad'],
  ];

  // ------------------------------------------------------------ editing

  bool _isDigit(String c) => c.isNotEmpty && c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;

  String get _last => _expr.isEmpty ? '' : _expr[_expr.length - 1];

  bool _isOperator(String c) => c == '+' || c == '−' || c == '×' || c == '÷' || c == '^';

  void _startEditing() {
    if (_evaluated) {
      _evaluated = false;
      _error = false;
    }
  }

  void _digit(String d) {
    setState(() {
      if (_evaluated) {
        _expr = '';
        _evaluated = false;
        _error = false;
      }
      if (d == '.') {
        final RegExpMatch? m = RegExp(r'[0-9.]*$').firstMatch(_expr);
        final String run = m == null ? '' : m.group(0) ?? '';
        if (run.contains('.')) return;
        if (run.isEmpty) {
          _expr += _last == ')' || _last == '%' ? '×0.' : '0.';
        } else {
          _expr += '.';
        }
        return;
      }
      if (_last == ')' || _last == '%' || _last == 'π' || _last == '!') _expr += '×';
      _expr += d;
    });
  }

  void _operator(String op) {
    setState(() {
      if (_evaluated && !_error) {
        _expr = _resultPlain;
      }
      _evaluated = false;
      _error = false;
      if (_expr.isEmpty) {
        if (op == '−') _expr = '−';
        return;
      }
      if (_expr == '−') return;
      if (_isOperator(_last)) {
        _expr = _expr.substring(0, _expr.length - 1) + op;
      } else if (_last == '(') {
        if (op == '−') _expr += op;
      } else {
        _expr += op;
      }
    });
  }

  void _percent() {
    setState(() {
      if (_evaluated && !_error) {
        _expr = _resultPlain;
        _evaluated = false;
      }
      if (_isDigit(_last) || _last == ')' || _last == '%') _expr += '%';
    });
  }

  void _append(String s) {
    setState(() {
      _startEditing();
      _expr += s;
    });
  }

  void _function(String name) {
    setState(() {
      _startEditing();
      if (_expr.isNotEmpty && (_isDigit(_last) || _last == ')' || _last == '%' || _last == 'π')) {
        _expr += '×';
      }
      _expr += '$name(';
    });
  }

  void _constant(String c) {
    setState(() {
      if (_evaluated) {
        _expr = '';
        _evaluated = false;
        _error = false;
      }
      if (_expr.isNotEmpty && (_isDigit(_last) || _last == ')' || _last == '%' || _last == 'π')) {
        _expr += '×';
      }
      _expr += c;
    });
  }

  void _open() {
    setState(() {
      if (_evaluated) {
        _expr = '';
        _evaluated = false;
        _error = false;
      }
      if (_expr.isNotEmpty && (_isDigit(_last) || _last == ')' || _last == '%')) _expr += '×';
      _expr += '(';
    });
  }

  void _close() {
    setState(() {
      _startEditing();
      final int opens = '('.allMatches(_expr).length;
      final int closes = ')'.allMatches(_expr).length;
      if (opens > closes && (_isDigit(_last) || _last == ')' || _last == '%' || _last == 'π' || _last == 'e' || _last == '!')) {
        _expr += ')';
      }
    });
  }

  void _backspace() {
    setState(() {
      if (_evaluated) {
        _evaluated = false;
        _error = false;
        return;
      }
      if (_expr.isEmpty) return;
      final RegExpMatch? fn = RegExp(r'(asin|acos|atan|sin|cos|tan|ln|log|sqrt)\($').firstMatch(_expr);
      if (fn != null) {
        _expr = _expr.substring(0, fn.start);
      } else {
        _expr = _expr.substring(0, _expr.length - 1);
      }
    });
  }

  void _clear() {
    setState(() {
      _expr = '';
      _evaluated = false;
      _error = false;
      _resultText = '';
      _resultPlain = '';
    });
  }

  String _closed(String e) {
    final int opens = '('.allMatches(e).length;
    final int closes = ')'.allMatches(e).length;
    String out = e;
    // Remove a dangling operator before closing, for example "5+(".
    while (out.isNotEmpty && (_isOperator(out[out.length - 1]))) {
      out = out.substring(0, out.length - 1);
    }
    for (int i = 0; i < opens - closes; i++) {
      out += ')';
    }
    return out;
  }

  double? _tryEvaluate(String e) {
    if (e.isEmpty) return null;
    try {
      final double v = CalcEngine(degrees: _degrees).evaluate(_closed(e));
      if (v.isNaN || v.isInfinite) return null;
      return v;
    } catch (_) {
      return null;
    }
  }

  void _equals() {
    if (_expr.isEmpty || _evaluated) return;
    final double? v = _tryEvaluate(_expr);
    setState(() {
      if (v == null) {
        _error = true;
        _evaluated = true;
        _resultText = t('error');
        _resultPlain = '';
        _shownExpr = _display(_expr);
        return;
      }
      _resultText = formatNumber(v);
      _resultPlain = formatNumber(v, india: false).replaceAll(',', '');
      _shownExpr = _display(_closed(_expr));
      _evaluated = true;
      _error = false;
      historyStore.add(_shownExpr, _resultText);
    });
  }

  /// Called by the home page when the user picks an entry in History.
  void insertValue(String plain) {
    setState(() {
      _expr = plain;
      _evaluated = false;
      _error = false;
    });
  }

  String _display(String raw) {
    return raw.replaceAllMapped(RegExp(r'\d+(\.\d*)?'), (Match m) => groupTyped(m.group(0) ?? ''));
  }

  Future<void> _copy() async {
    if (_resultPlain.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: _resultPlain));
    if (mounted) showToast(context, t('copied'));
  }

  void _press(_K k) {
    switch (k.label) {
      case 'C':
        _clear();
      case '⌫':
        _backspace();
      case '%':
        _percent();
      case '÷':
      case '×':
      case '−':
      case '+':
        _operator(k.label);
      case '=':
        _equals();
      case 'Sci':
        setState(() => _sci = !_sci);
      default:
        _digit(k.label);
    }
  }

  void _pressSci(String s) {
    switch (s) {
      case 'sin':
      case 'cos':
      case 'tan':
      case 'ln':
      case 'log':
      case 'asin':
      case 'acos':
      case 'atan':
        _function(s);
      case 'eˣ':
        _function('exp');
      case '10ˣ':
        _append(_expr.isNotEmpty && (_isDigit(_last) || _last == ')') ? '×10^(' : '10^(');
      case '√':
        _function('sqrt');
      case 'x²':
        if (_isDigit(_last) || _last == ')' || _last == 'π' || _last == 'e') _append('^2');
      case 'xʸ':
        if (_isDigit(_last) || _last == ')' || _last == 'π' || _last == 'e') _append('^');
      case 'x!':
        if (_isDigit(_last) || _last == ')') _append('!');
      case '1/x':
        _append(_expr.isNotEmpty && (_isDigit(_last) || _last == ')') ? '×1÷(' : '1÷(');
      case 'π':
        _constant('π');
      case 'e':
        _constant('e');
      case '(':
        _open();
      case ')':
        _close();
      case 'Rad':
        setState(() => _degrees = !_degrees);
    }
  }

  // ---------------------------------------------------------------- UI

  Widget _key(BuildContext context, _K k) {
    final MimiColors c = context.mc;
    Color bg;
    Color fg;
    switch (k.kind) {
      case _Kind.op:
      case _Kind.eq:
        bg = c.accent;
        fg = c.onAccent;
      case _Kind.top:
        bg = c.topKeyBg;
        fg = c.accentText;
      default:
        bg = c.keyBg;
        fg = c.text;
    }
    final bool sciActive = k.label == 'Sci' && _sci;
    if (sciActive) {
      bg = c.accent;
      fg = c.onAccent;
    }
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Tap(
          onTap: () => _press(k),
          onLongPress: k.label == '⌫' ? _clear : null,
          child: Container(
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(22)),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: k.icon != null
                  ? Icon(k.icon, color: fg, size: 26)
                  : Text(
                      k.label,
                      style: TextStyle(
                        color: fg,
                        fontSize: k.kind == _Kind.op || k.kind == _Kind.eq ? 30 : (k.label == 'Sci' ? 18 : 28),
                        fontWeight: k.kind == _Kind.top ? FontWeight.w500 : FontWeight.w400,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _keypad(BuildContext context) {
    return Column(
      children: <Widget>[
        for (final List<_K> row in _std)
          Expanded(
            child: Row(children: <Widget>[for (final _K k in row) _key(context, k)]),
          ),
      ],
    );
  }

  Widget _sciKey(BuildContext context, String s) {
    final MimiColors c = context.mc;
    final bool isMode = s == 'Rad';
    final String label = isMode ? (_degrees ? 'Deg' : 'Rad') : s;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Tap(
          onTap: () => _pressSci(s),
          child: Container(
            decoration: BoxDecoration(color: isMode ? c.topKeyBg : c.keyBg, borderRadius: BorderRadius.circular(16)),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, style: TextStyle(color: isMode ? c.accentText : c.text, fontSize: 17, fontWeight: FontWeight.w500)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _sciGrid(BuildContext context) {
    return Column(
      children: <Widget>[
        for (final List<String> row in _sciRows)
          Expanded(child: Row(children: <Widget>[for (final String s in row) _sciKey(context, s)])),
      ],
    );
  }

  Widget _screen(BuildContext context, {required bool compact}) {
    final MimiColors c = context.mc;
    String small = '';
    String big;
    if (_evaluated) {
      small = _error ? _shownExpr : '$_shownExpr =';
      big = _resultText;
    } else {
      big = _expr.isEmpty ? '0' : _display(_expr);
      final bool hasOperation = RegExp(r'[+−×÷^%!(√πe]|[a-z]').hasMatch(_expr);
      if (hasOperation) {
        final double? v = _tryEvaluate(_expr);
        if (v != null) small = formatNumber(v);
      }
    }
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: EdgeInsets.fromLTRB(22, 0, 22, compact ? 2 : 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            SizedBox(
              height: 24,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(small, style: TextStyle(color: c.muted, fontSize: 17)),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                big,
                maxLines: 1,
                style: TextStyle(
                  color: _error ? const Color(0xFFFF5A4D) : c.text,
                  fontSize: compact ? 38 : 56,
                  fontWeight: FontWeight.w300,
                  letterSpacing: -1,
                ),
              ),
            ),
            SizedBox(
              height: compact ? 30 : 40,
              child: Align(
                alignment: Alignment.centerRight,
                child: _evaluated && !_error
                    ? Tap(
                        onTap: _copy,
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(9, 4, 11, 4),
                          decoration: BoxDecoration(
                            border: Border.all(color: c.accentText),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Icon(Icons.copy_rounded, size: 14, color: c.accentText),
                              const SizedBox(width: 5),
                              Text(t('copy'), style: TextStyle(color: c.accentText, fontSize: 12, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool landscape = MediaQuery.of(context).orientation == Orientation.landscape;
    if (landscape) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: <Widget>[
            Expanded(flex: 3, child: _screen(context, compact: true)),
            Expanded(
              flex: 8,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
                child: Row(
                  children: <Widget>[
                    Expanded(flex: 5, child: _sciGrid(context)),
                    const SizedBox(width: 10),
                    Expanded(flex: 4, child: _keypad(context)),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        children: <Widget>[
          Expanded(flex: _sci ? 3 : 4, child: _screen(context, compact: _sci)),
          if (_sci)
            Expanded(
              flex: 3,
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: _sciGrid(context)),
            ),
          Expanded(
            flex: 6,
            child: Padding(padding: const EdgeInsets.fromLTRB(10, 0, 10, 4), child: _keypad(context)),
          ),
        ],
      ),
    );
  }
}
