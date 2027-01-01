import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'ui.dart';

/// Holds the text of one number box and knows how to type into it.
/// The text is kept plain (no commas), for example "1234.5" or "-20".
class NumController extends ChangeNotifier {
  NumController({
    String text = '',
    this.maxDecimals = 8,
    this.allowNegative = false,
    this.maxIntDigits = 15,
  }) : _text = text;

  final int maxDecimals;
  final bool allowNegative;
  final int maxIntDigits;
  String _text;

  String get text => _text;
  bool get isEmpty => _text.isEmpty;
  double? get value => parseNumber(_text);

  void _set(String s) {
    if (s == _text) return;
    _text = s;
    notifyListeners();
  }

  void setText(String s) => _set(s);

  /// Puts a number into the box (used when another box is being edited).
  void setNumber(double v) {
    if (v.isNaN || v.isInfinite) {
      _set('');
      return;
    }
    _set(plainNumber(v, maxDecimals));
  }

  void clear() => _set('');

  void backspace() {
    if (_text.isEmpty) return;
    String s = _text.substring(0, _text.length - 1);
    if (s == '-') s = '';
    _set(s);
  }

  void toggleSign() {
    if (!allowNegative) return;
    _set(_text.startsWith('-') ? _text.substring(1) : '-$_text');
  }

  /// Types a digit, "00" or ".".
  void type(String ch) {
    if (ch == '.') {
      if (_text.contains('.')) return;
      if (_text.isEmpty || _text == '-') {
        _set('${_text}0.');
      } else {
        _set('$_text.');
      }
      return;
    }
    final bool neg = _text.startsWith('-');
    final String body = neg ? _text.substring(1) : _text;
    final int dot = body.indexOf('.');
    if (dot == -1) {
      String keep = body;
      if (body == '0' || body.isEmpty) {
        if (ch.replaceAll('0', '').isEmpty) {
          _set('${neg ? '-' : ''}0');
          return;
        }
        keep = '';
      }
      if (keep.length + ch.length > maxIntDigits) return;
      _set('${neg ? '-' : ''}$keep$ch');
    } else {
      if (body.length - dot - 1 + ch.length > maxDecimals) return;
      _set('$_text$ch');
    }
  }
}

/// A number as plain text without commas, with useless zeros removed.
String plainNumber(double v, int decimals) {
  return formatNumber(v, maxDecimals: decimals, india: false).replaceAll(',', '');
}

/// Knows which box is being typed in and what "Next" should do.
class KeyboardController extends ChangeNotifier {
  NumController? active;
  List<NumController> order = <NumController>[];
  VoidCallback? onSubmit;

  void open(NumController c) {
    active = c;
    notifyListeners();
  }

  void close() {
    if (active == null) return;
    active = null;
    notifyListeners();
  }

  /// Goes to the next box, or closes the keyboard after the last one.
  void next() {
    final NumController? a = active;
    if (a == null) return;
    final int i = order.indexOf(a);
    if (i >= 0 && i < order.length - 1) {
      active = order[i + 1];
      notifyListeners();
    } else {
      active = null;
      notifyListeners();
      onSubmit?.call();
    }
  }
}

/// A box that shows a number and opens the app keyboard when touched.
class NumField extends StatefulWidget {
  const NumField({
    super.key,
    required this.controller,
    required this.kb,
    required this.label,
    this.suffix,
    this.prefix,
  });

  final NumController controller;
  final KeyboardController kb;
  final String label;
  final String? suffix;
  final String? prefix;

  @override
  State<NumField> createState() => _NumFieldState();
}

class _NumFieldState extends State<NumField> {
  @override
  void initState() {
    super.initState();
    widget.kb.addListener(_onKeyboard);
  }

  @override
  void didUpdateWidget(NumField old) {
    super.didUpdateWidget(old);
    if (old.kb != widget.kb) {
      old.kb.removeListener(_onKeyboard);
      widget.kb.addListener(_onKeyboard);
    }
  }

  @override
  void dispose() {
    widget.kb.removeListener(_onKeyboard);
    super.dispose();
  }

  void _onKeyboard() {
    if (widget.kb.active != widget.controller) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Scrollable.ensureVisible(
        context,
        alignment: 0.25,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    return ListenableBuilder(
      listenable: Listenable.merge(<Listenable>[widget.controller, widget.kb]),
      builder: (BuildContext context, Widget? _) {
        final bool on = widget.kb.active == widget.controller;
        final String shown = groupTyped(widget.controller.text);
        return Tap(
          vibrate: false,
          onTap: () => widget.kb.open(widget.controller),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            decoration: BoxDecoration(
              color: c.card,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: on ? c.accent : Colors.transparent, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(widget.label, style: TextStyle(color: c.muted, fontSize: 12)),
                const SizedBox(height: 2),
                Row(
                  children: <Widget>[
                    if (widget.prefix != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: Text(widget.prefix!, style: TextStyle(color: c.accentText, fontSize: 24, fontWeight: FontWeight.w400)),
                      ),
                    Expanded(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                shown.isEmpty ? '0' : shown,
                                maxLines: 1,
                                overflow: TextOverflow.fade,
                                softWrap: false,
                                style: TextStyle(
                                  color: shown.isEmpty ? c.muted.withAlpha(120) : c.text,
                                  fontSize: 28,
                                  fontWeight: FontWeight.w300,
                                ),
                              ),
                            ),
                            if (on) Container(width: 2, height: 28, margin: const EdgeInsets.only(left: 2), color: c.accent),
                          ],
                        ),
                      ),
                    ),
                    if (widget.suffix != null)
                      Text(widget.suffix!, style: TextStyle(color: c.accentText, fontSize: 14, fontWeight: FontWeight.w600)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// The app's own number keyboard. No other keyboard is ever opened.
class MimiKeyboard extends StatelessWidget {
  const MimiKeyboard({super.key, required this.kb});

  final KeyboardController kb;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final bool landscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final double h = landscape ? 36 : 48;
    return ListenableBuilder(
      listenable: kb,
      builder: (BuildContext context, Widget? _) {
        final NumController? a = kb.active;
        if (a == null) return const SizedBox.shrink();
        Widget key(String label, {VoidCallback? onTap, VoidCallback? onLong, Widget? icon, Color? bg, Color? fg, bool enabled = true}) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Tap(
                onTap: enabled ? onTap : null,
                onLongPress: onLong,
                child: Container(
                  height: h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: bg ?? (c.isDark ? const Color(0xFF1E1E22) : Colors.white),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: icon ??
                      Text(
                        label,
                        style: TextStyle(
                          color: (fg ?? c.text).withAlpha(enabled ? 255 : 70),
                          fontSize: 21,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                ),
              ),
            ),
          );
        }

        Widget digit(String d) => key(d, onTap: () => a.type(d));
        final Color fn = c.isDark ? const Color(0xFF2B2B30) : const Color(0xFFE5E8EC);
        return Directionality(
          textDirection: TextDirection.ltr,
          child: Container(
            color: c.keyboardBg,
            padding: EdgeInsets.fromLTRB(8, 6, 8, 6 + MediaQuery.of(context).padding.bottom * 0.5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(children: <Widget>[
                  digit('7'),
                  digit('8'),
                  digit('9'),
                  key('', icon: Icon(Icons.backspace_outlined, color: c.accentText, size: 22), bg: fn, onTap: a.backspace, onLong: a.clear),
                ]),
                Row(children: <Widget>[
                  digit('4'),
                  digit('5'),
                  digit('6'),
                  key('C', bg: fn, fg: c.accentText, onTap: a.clear),
                ]),
                Row(children: <Widget>[
                  digit('1'),
                  digit('2'),
                  digit('3'),
                  key('.', onTap: () => a.type('.')),
                ]),
                Row(children: <Widget>[
                  key('±', bg: fn, fg: c.accentText, enabled: a.allowNegative, onTap: a.toggleSign),
                  digit('0'),
                  digit('00'),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Tap(
                        onTap: kb.next,
                        child: Container(
                          height: h,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: c.accent, borderRadius: BorderRadius.circular(14)),
                          child: Text(t('next'), style: TextStyle(color: c.onAccent, fontSize: 16, fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ),
                  ),
                ]),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Gives pages an easy way to create number boxes, show the keyboard and
/// show their results after "Next" was pressed.
mixin FormMixin<T extends StatefulWidget> on State<T> {
  final KeyboardController kb = KeyboardController();
  final List<NumController> _all = <NumController>[];

  /// True after the user pressed Next on the last box.
  bool submitted = false;

  NumController numCtl(String initial, {int decimals = 8, bool negative = false, int maxInt = 15}) {
    final NumController c = NumController(
      text: initial,
      maxDecimals: decimals,
      allowNegative: negative,
      maxIntDigits: maxInt,
    );
    c.addListener(_changed);
    _all.add(c);
    return c;
  }

  void _changed() {
    if (mounted && submitted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    kb.onSubmit = () {
      if (mounted) setState(() => submitted = true);
    };
  }

  @override
  void dispose() {
    kb.dispose();
    for (final NumController c in _all) {
      c.dispose();
    }
    super.dispose();
  }
}
