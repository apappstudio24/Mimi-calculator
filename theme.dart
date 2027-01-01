import 'package:flutter/material.dart';

/// Accent colors the user can pick in Settings. Index 0 is the default orange.
const List<Color> kAccentColors = <Color>[
  Color(0xFFFF7A00),
  Color(0xFF19D3C5),
  Color(0xFFA66BFF),
  Color(0xFFFF4D7D),
  Color(0xFF3D8BFF),
  Color(0xFF7ED957),
];

/// All colors used by the app screens, for both the dark and the light theme.
@immutable
class MimiColors extends ThemeExtension<MimiColors> {
  const MimiColors({
    required this.isDark,
    required this.bg,
    required this.keyBg,
    required this.topKeyBg,
    required this.card,
    required this.line,
    required this.text,
    required this.muted,
    required this.accent,
    required this.accentText,
    required this.onAccent,
    required this.keyboardBg,
  });

  final bool isDark;
  final Color bg;
  final Color keyBg;
  final Color topKeyBg;
  final Color card;
  final Color line;
  final Color text;
  final Color muted;
  final Color accent;
  final Color accentText;
  final Color onAccent;
  final Color keyboardBg;

  static MimiColors of(BuildContext context) {
    return Theme.of(context).extension<MimiColors>() ??
        MimiColors.dark(kAccentColors.first);
  }

  static Color _onColor(Color c) {
    return c.computeLuminance() > 0.45 ? Colors.black : Colors.white;
  }

  static MimiColors dark(Color accent) {
    return MimiColors(
      isDark: true,
      bg: const Color(0xFF000000),
      keyBg: const Color(0xFF1C1C1F),
      topKeyBg: const Color(0xFF2B2B30),
      card: const Color(0xFF141416),
      line: const Color(0xFF26262A),
      text: const Color(0xFFFFFFFF),
      muted: const Color(0xFF8E8E93),
      accent: accent,
      accentText: Color.lerp(accent, Colors.white, 0.08) ?? accent,
      onAccent: _onColor(accent),
      keyboardBg: const Color(0xFF0B0B0D),
    );
  }

  static MimiColors light(Color accent) {
    return MimiColors(
      isDark: false,
      bg: const Color(0xFFFFFFFF),
      keyBg: const Color(0xFFF1F2F5),
      topKeyBg: const Color(0xFFE5E8EC),
      card: const Color(0xFFF4F5F7),
      line: const Color(0xFFE3E5E9),
      text: const Color(0xFF15171A),
      muted: const Color(0xFF7A7F87),
      accent: accent,
      accentText: Color.lerp(accent, Colors.black, 0.12) ?? accent,
      onAccent: _onColor(accent),
      keyboardBg: const Color(0xFFF2F3F6),
    );
  }

  @override
  MimiColors copyWith({Color? accent}) {
    final a = accent ?? this.accent;
    return MimiColors(
      isDark: isDark,
      bg: bg,
      keyBg: keyBg,
      topKeyBg: topKeyBg,
      card: card,
      line: line,
      text: text,
      muted: muted,
      accent: a,
      accentText: accentText,
      onAccent: _onColor(a),
      keyboardBg: keyboardBg,
    );
  }

  @override
  MimiColors lerp(ThemeExtension<MimiColors>? other, double t) {
    if (other is! MimiColors) return this;
    return t < 0.5 ? this : other;
  }
}

/// Short way to read the colors: `context.mc.accent`.
extension MimiContext on BuildContext {
  MimiColors get mc => MimiColors.of(this);
}

/// Builds the Flutter theme for the given brightness and accent color number.
ThemeData buildTheme(Brightness brightness, int accentIndex) {
  final int index = accentIndex < 0 || accentIndex >= kAccentColors.length
      ? 0
      : accentIndex;
  final Color accent = kAccentColors[index];
  final MimiColors c = brightness == Brightness.dark
      ? MimiColors.dark(accent)
      : MimiColors.light(accent);

  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: accent,
    brightness: brightness,
  ).copyWith(
    primary: c.accent,
    onPrimary: c.onAccent,
    surface: c.bg,
    onSurface: c.text,
  );

  final TextTheme baseText = ThemeData(brightness: brightness).textTheme;

  return ThemeData(
    brightness: brightness,
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.bg,
    canvasColor: c.bg,
    dividerColor: c.line,
    textTheme: baseText.apply(bodyColor: c.text, displayColor: c.text),
    extensions: <ThemeExtension<dynamic>>[c],
  );
}
