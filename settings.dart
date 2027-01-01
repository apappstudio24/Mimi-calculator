import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The one settings object used by the whole app. It is created in main().
late SettingsController settings;

Future<void> initSettings() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  settings = SettingsController(prefs);
}

/// Keeps the user's choices (theme, number format, language, vibration,
/// accent color) and saves them on the phone.
class SettingsController extends ChangeNotifier {
  SettingsController(this._prefs)
      : _themeMode = _readTheme(_prefs),
        _india = _prefs.getBool('india') ?? true,
        _language = _prefs.getString('lang') ?? 'en',
        _vibration = _prefs.getBool('vibration') ?? false,
        _accent = _prefs.getInt('accent') ?? 0;

  final SharedPreferences _prefs;
  ThemeMode _themeMode;
  bool _india;
  String _language;
  bool _vibration;
  int _accent;

  static ThemeMode _readTheme(SharedPreferences prefs) {
    final String? name = prefs.getString('theme');
    for (final ThemeMode mode in ThemeMode.values) {
      if (mode.name == name) return mode;
    }
    return ThemeMode.dark;
  }

  ThemeMode get themeMode => _themeMode;
  set themeMode(ThemeMode value) {
    if (value == _themeMode) return;
    _themeMode = value;
    _prefs.setString('theme', value.name);
    notifyListeners();
  }

  /// true = Indian style (12,34,567), false = global style (1,234,567).
  bool get indiaFormat => _india;
  set indiaFormat(bool value) {
    if (value == _india) return;
    _india = value;
    _prefs.setBool('india', value);
    notifyListeners();
  }

  String get language => _language;
  set language(String value) {
    if (value == _language) return;
    _language = value;
    _prefs.setString('lang', value);
    notifyListeners();
  }

  bool get vibration => _vibration;
  set vibration(bool value) {
    if (value == _vibration) return;
    _vibration = value;
    _prefs.setBool('vibration', value);
    notifyListeners();
  }

  int get accent => _accent;
  set accent(int value) {
    if (value == _accent) return;
    _accent = value;
    _prefs.setInt('accent', value);
    notifyListeners();
  }
}

/// Small vibration on key press. Does nothing while Vibration is switched off.
void haptic() {
  if (settings.vibration) {
    HapticFeedback.lightImpact();
  }
}
