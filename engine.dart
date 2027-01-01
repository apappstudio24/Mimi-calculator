import 'dart:math' as math;

/// Evaluates calculator text such as "8,45,000÷24+15%" or "sin(30)×2".
/// Throws a [FormatException] when the text cannot be calculated.
class CalcEngine {
  CalcEngine({this.degrees = true});

  /// true = degrees, false = radians (for sin, cos, tan and their inverses).
  final bool degrees;

  late List<_Token> _tokens;
  int _pos = 0;

  double evaluate(String input) {
    _tokens = _tokenize(input);
    _pos = 0;
    if (_tokens.isEmpty) throw const FormatException('empty');
    final _Val v = _parseExpr();
    if (_pos != _tokens.length) throw const FormatException('unexpected');
    if (v.v.isNaN) throw const FormatException('not a number');
    return v.v;
  }

  // ---------------------------------------------------------- tokens

  static List<_Token> _tokenize(String s) {
    final List<_Token> out = <_Token>[];
    int i = 0;
    while (i < s.length) {
      final String ch = s[i];
      if (ch == ' ') {
        i++;
        continue;
      }
      if (_isDigit(ch) || ch == '.') {
        int j = i;
        while (j < s.length &&
            (_isDigit(s[j]) ||
                s[j] == '.' ||
                (s[j] == ',' && j + 1 < s.length && _isDigit(s[j + 1]) && j > i && _isDigit(s[j - 1])))) {
          j++;
        }
        if (j < s.length && s[j] == 'E' && j + 1 < s.length) {
          int k = j + 1;
          if (s[k] == '-' || s[k] == '+') k++;
          if (k < s.length && _isDigit(s[k])) {
            while (k < s.length && _isDigit(s[k])) {
              k++;
            }
            j = k;
          }
        }
        final double? v = double.tryParse(s.substring(i, j).replaceAll(',', ''));
        if (v == null) throw const FormatException('bad number');
        out.add(_Token.number(v));
        i = j;
        continue;
      }
      if (_isLetter(ch)) {
        int j = i;
        while (j < s.length && _isLetter(s[j])) {
          j++;
        }
        out.add(_Token.name(s.substring(i, j)));
        i = j;
        continue;
      }
      switch (ch) {
        case '+':
        case '-':
        case '−':
        case '×':
        case '*':
        case '÷':
        case '/':
        case '^':
        case '%':
        case '!':
        case '(':
        case ')':
        case '√':
        case 'π':
          out.add(_Token.op(ch));
          i++;
          break;
        default:
          throw FormatException('bad character $ch');
      }
    }
    return out;
  }

  static bool _isDigit(String c) => c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;

  static bool _isLetter(String c) {
    final int u = c.codeUnitAt(0);
    return (u >= 65 && u <= 90 && c != 'E') || (u >= 97 && u <= 122);
  }

  // ---------------------------------------------------------- parser

  _Token? get _peek => _pos < _tokens.length ? _tokens[_pos] : null;

  bool _isOp(String o) => _peek != null && _peek!.isOp && _peek!.text == o;

  bool get _startsPrimary {
    final _Token? t = _peek;
    if (t == null) return false;
    if (t.isNumber || t.isName) return true;
    return t.isOp && (t.text == '(' || t.text == '√' || t.text == 'π');
  }

  _Val _parseExpr() {
    _Val left = _parseTerm();
    while (true) {
      if (_isOp('+') || _isOp('-') || _isOp('−')) {
        final bool plus = _peek!.text == '+';
        _pos++;
        _Val right = _parseTerm();
        if (right.percent) right = _Val(left.v * right.v, false);
        left = _Val(plus ? left.v + right.v : left.v - right.v, false);
      } else {
        return left;
      }
    }
  }

  _Val _parseTerm() {
    _Val left = _parsePower();
    while (true) {
      if (_isOp('×') || _isOp('*')) {
        _pos++;
        final _Val right = _parsePower();
        left = _Val(left.v * right.v, false);
      } else if (_isOp('÷') || _isOp('/')) {
        _pos++;
        final _Val right = _parsePower();
        if (right.v == 0) throw const FormatException('divide by zero');
        left = _Val(left.v / right.v, false);
      } else if (_startsPrimary) {
        final _Val right = _parsePower();
        left = _Val(left.v * right.v, false);
      } else {
        return left;
      }
    }
  }

  _Val _parsePower() {
    final _Val base = _parseUnary();
    if (_isOp('^')) {
      _pos++;
      final _Val exp = _parsePower();
      final double r = math.pow(base.v, exp.v).toDouble();
      return _Val(r, false);
    }
    return base;
  }

  _Val _parseUnary() {
    if (_isOp('-') || _isOp('−')) {
      _pos++;
      final _Val v = _parseUnary();
      return _Val(-v.v, v.percent);
    }
    if (_isOp('+')) {
      _pos++;
      return _parseUnary();
    }
    return _parsePostfix();
  }

  _Val _parsePostfix() {
    _Val v = _parsePrimary();
    while (true) {
      if (_isOp('%')) {
        _pos++;
        v = _Val(v.v / 100, true);
      } else if (_isOp('!')) {
        _pos++;
        v = _Val(_factorial(v.v), false);
      } else {
        return v;
      }
    }
  }

  _Val _parsePrimary() {
    final _Token? t = _peek;
    if (t == null) throw const FormatException('unexpected end');
    if (t.isNumber) {
      _pos++;
      return _Val(t.number, false);
    }
    if (t.isOp && t.text == 'π') {
      _pos++;
      return const _Val(math.pi, false);
    }
    if (t.isOp && t.text == '(') {
      _pos++;
      final _Val v = _parseExpr();
      if (!_isOp(')')) throw const FormatException('missing )');
      _pos++;
      return _Val(v.v, false);
    }
    if (t.isOp && t.text == '√') {
      _pos++;
      final _Val v = _parseUnaryForFunction();
      if (v.v < 0) throw const FormatException('negative root');
      return _Val(math.sqrt(v.v), false);
    }
    if (t.isName) {
      _pos++;
      final String n = t.text;
      if (n == 'e') return const _Val(math.e, false);
      if (n == 'pi') return const _Val(math.pi, false);
      final _Val arg = _parseUnaryForFunction();
      return _Val(_apply(n, arg.v), false);
    }
    throw FormatException('unexpected ${t.text}');
  }

  /// The thing after a function name: usually "( ... )".
  _Val _parseUnaryForFunction() {
    if (_isOp('(')) {
      _pos++;
      final _Val v = _parseExpr();
      if (_isOp(')')) _pos++;
      return v;
    }
    return _parsePostfixNoCall();
  }

  _Val _parsePostfixNoCall() {
    if (_isOp('-') || _isOp('−')) {
      _pos++;
      final _Val v = _parsePostfixNoCall();
      return _Val(-v.v, v.percent);
    }
    return _parsePrimary();
  }

  double _toRad(double x) => degrees ? x * math.pi / 180 : x;
  double _fromRad(double x) => degrees ? x * 180 / math.pi : x;

  double _apply(String name, double x) {
    switch (name) {
      case 'sin':
        return _clean(math.sin(_toRad(x)));
      case 'cos':
        return _clean(math.cos(_toRad(x)));
      case 'tan':
        final double c = math.cos(_toRad(x));
        if (c.abs() < 1e-12) throw const FormatException('tan undefined');
        return _clean(math.tan(_toRad(x)));
      case 'asin':
        if (x < -1 || x > 1) throw const FormatException('asin range');
        return _fromRad(math.asin(x));
      case 'acos':
        if (x < -1 || x > 1) throw const FormatException('acos range');
        return _fromRad(math.acos(x));
      case 'atan':
        return _fromRad(math.atan(x));
      case 'ln':
        if (x <= 0) throw const FormatException('ln range');
        return math.log(x);
      case 'log':
        if (x <= 0) throw const FormatException('log range');
        return math.log(x) / math.ln10;
      case 'sqrt':
        if (x < 0) throw const FormatException('sqrt range');
        return math.sqrt(x);
      case 'cbrt':
        return x < 0 ? -math.pow(-x, 1 / 3).toDouble() : math.pow(x, 1 / 3).toDouble();
      case 'exp':
        return math.exp(x);
      case 'abs':
        return x.abs();
      default:
        throw FormatException('unknown function $name');
    }
  }

  /// Removes tiny rounding noise such as sin(180) = 1.2e-16.
  static double _clean(double x) => x.abs() < 1e-12 ? 0 : x;

  static double _factorial(double x) {
    if (x < 0 || x != x.roundToDouble() || x > 170) {
      throw const FormatException('factorial range');
    }
    double r = 1;
    for (int i = 2; i <= x.toInt(); i++) {
      r *= i;
    }
    return r;
  }
}

class _Val {
  const _Val(this.v, this.percent);

  final double v;
  final bool percent;
}

class _Token {
  _Token.number(double n)
      : text = '',
        number = n,
        isNumber = true,
        isName = false,
        isOp = false;
  _Token.name(this.text)
      : number = 0,
        isNumber = false,
        isName = true,
        isOp = false;
  _Token.op(this.text)
      : number = 0,
        isNumber = false,
        isName = false,
        isOp = true;

  final String text;
  final double number;
  final bool isNumber;
  final bool isName;
  final bool isOp;
}
