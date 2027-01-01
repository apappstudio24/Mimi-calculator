import 'settings.dart';

/// Adds commas to a string of digits.
/// India style: 12,34,567   Global style: 1,234,567
String groupDigits(String digits, {bool? india}) {
  final bool useIndia = india ?? settings.indiaFormat;
  if (digits.length <= 3) return digits;

  if (!useIndia) {
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
      out.write(digits[i]);
    }
    return out.toString();
  }

  final String lastThree = digits.substring(digits.length - 3);
  String rest = digits.substring(0, digits.length - 3);
  final List<String> parts = <String>[];
  while (rest.length > 2) {
    parts.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) parts.insert(0, rest);
  return '${parts.join(',')},$lastThree';
}

/// Adds commas to text that is being typed, like "1234.50" or "-12.".
/// Keeps the decimal point and trailing zeros exactly as typed.
String groupTyped(String raw, {bool? india}) {
  if (raw.isEmpty) return raw;
  String s = raw;
  bool negative = false;
  if (s.startsWith('-')) {
    negative = true;
    s = s.substring(1);
  }
  final int dot = s.indexOf('.');
  final String intPart = dot == -1 ? s : s.substring(0, dot);
  final String fracPart = dot == -1 ? '' : s.substring(dot);
  return '${negative ? '-' : ''}${groupDigits(intPart, india: india)}$fracPart';
}

String _trimZeros(String s) {
  if (!s.contains('.')) return s;
  String out = s.replaceFirst(RegExp(r'0+$'), '');
  if (out.endsWith('.')) out = out.substring(0, out.length - 1);
  return out;
}

String _scientific(double v) {
  final String s = v.toStringAsExponential(8);
  final int e = s.indexOf('e');
  final String mantissa = _trimZeros(s.substring(0, e));
  String exponent = s.substring(e + 1);
  if (exponent.startsWith('+')) exponent = exponent.substring(1);
  return '${mantissa}E$exponent';
}

/// Turns a number into text for the screen. Removes useless zeros
/// (so 0.1 + 0.2 shows as 0.3) and adds commas.
String formatNumber(double v, {int maxDecimals = 8, bool? india}) {
  if (v.isNaN) return 'Error';
  if (v.isInfinite) return v < 0 ? '-∞' : '∞';
  if (v == 0) return '0';
  final double abs = v.abs();
  if (abs >= 1e15 || abs < 1e-8) return _scientific(v);
  String s = _trimZeros(v.toStringAsFixed(maxDecimals));
  if (s == '-0' || s.isEmpty) s = '0';
  return groupTyped(s, india: india);
}

/// Money text with a fixed number of decimals, for example
/// money(1234567.5, symbol: '₹ ', decimals: 2) gives "₹ 12,34,567.50".
String money(double v, {String symbol = '', int decimals = 0, bool? india}) {
  if (v.isNaN || v.isInfinite) return '—';
  final String fixed = v.abs().toStringAsFixed(decimals);
  final bool negative = v < 0 && double.parse(fixed) != 0;
  final List<String> parts = fixed.split('.');
  final String whole = groupDigits(parts[0], india: india);
  final String fraction = decimals > 0 && parts.length > 1 ? '.${parts[1]}' : '';
  return '${negative ? '-' : ''}$symbol$whole$fraction';
}

/// Short text for chart labels: 1.5L, 2Cr (India) or 1.5K, 2M (global).
String compactNumber(double v, {bool? india}) {
  final bool useIndia = india ?? settings.indiaFormat;
  final double a = v.abs();
  final String sign = v < 0 ? '-' : '';
  double d = a;
  String suffix = '';
  if (useIndia) {
    if (a >= 1e7) {
      d = a / 1e7;
      suffix = 'Cr';
    } else if (a >= 1e5) {
      d = a / 1e5;
      suffix = 'L';
    } else if (a >= 1e3) {
      d = a / 1e3;
      suffix = 'K';
    }
  } else {
    if (a >= 1e9) {
      d = a / 1e9;
      suffix = 'B';
    } else if (a >= 1e6) {
      d = a / 1e6;
      suffix = 'M';
    } else if (a >= 1e3) {
      d = a / 1e3;
      suffix = 'K';
    }
  }
  final int decimals = d >= 100 || d == d.roundToDouble() ? 0 : 1;
  String s = d.toStringAsFixed(decimals);
  if (s.endsWith('.0')) s = s.substring(0, s.length - 2);
  return '$sign$s$suffix';
}

/// Reads a number from text that may contain commas. Returns null if it
/// is not a valid number (for example an empty box or just "-").
double? parseNumber(String text) {
  String s = text.replaceAll(',', '').replaceAll(' ', '').replaceAll('−', '-');
  if (s.isEmpty || s == '-' || s == '.' || s == '-.') return null;
  if (s.endsWith('.')) s = s.substring(0, s.length - 1);
  return double.tryParse(s);
}

/// Currency sign in front of amounts. Shown for the India format only.
String get currencyPrefix => settings.indiaFormat ? '₹ ' : '';

/// Sign used inside number boxes (null when no sign is wanted).
String? get currencyBoxPrefix => settings.indiaFormat ? '₹' : null;

/// Amount with the currency sign and a fixed number of decimals.
String fmtMoney(double v, {int decimals = 0}) => money(v, symbol: currencyPrefix, decimals: decimals);
