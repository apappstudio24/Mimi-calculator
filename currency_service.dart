import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/currency_data.dart';

/// Downloads and remembers exchange rates. Works offline with the last
/// saved rates.
class CurrencyService extends ChangeNotifier {
  static const String _url = 'https://open.er-api.com/v6/latest/USD';

  Map<String, double> rates = Map<String, double>.of(kFallbackRates);

  /// When the rates were published by the provider (null = built-in rates).
  DateTime? updated;

  /// true while the rates in use were downloaded in this session.
  bool live = false;
  bool loading = false;
  int _lastFetch = 0;
  SharedPreferences? _prefs;

  bool get hasSavedRates => updated != null;

  Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    final String? raw = prefs.getString('fx_json');
    if (raw != null) _apply(raw, save: false);
  }

  bool _apply(String body, {required bool save}) {
    try {
      final Object? data = jsonDecode(body);
      if (data is! Map) return false;
      final Object? r = data['rates'];
      if (r is! Map || r.isEmpty) return false;
      final Map<String, double> parsed = <String, double>{};
      r.forEach((Object? k, Object? v) {
        if (k is String && v is num && v > 0) parsed[k] = v.toDouble();
      });
      if (parsed.length < 10) return false;
      rates = parsed;
      final Object? unix = data['time_last_update_unix'];
      updated = unix is int ? DateTime.fromMillisecondsSinceEpoch(unix * 1000) : DateTime.now();
      if (save) _prefs?.setString('fx_json', body);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Downloads fresh rates. Does nothing if rates were fetched less than an
  /// hour ago, unless [force] is true.
  Future<void> refresh({bool force = false}) async {
    if (loading) return;
    final int now = DateTime.now().millisecondsSinceEpoch;
    if (!force && live && now - _lastFetch < 3600 * 1000) return;
    loading = true;
    notifyListeners();
    try {
      final http.Response res = await http.get(Uri.parse(_url)).timeout(const Duration(seconds: 12));
      if (res.statusCode == 200 && _apply(res.body, save: true)) {
        live = true;
        _lastFetch = now;
      }
    } catch (e) {
      debugPrint('Rates could not be downloaded: $e');
    }
    loading = false;
    notifyListeners();
  }

  /// Currency codes that can be chosen, popular ones first.
  List<String> get codes {
    final List<String> all = rates.keys.toList()..sort();
    final List<String> first = <String>[for (final String c in kPopularCurrencies) if (rates.containsKey(c)) c];
    return <String>[...first, ...all.where((String c) => !first.contains(c))];
  }

  double convert(double amount, String from, String to) {
    final double? a = rates[from];
    final double? b = rates[to];
    if (a == null || b == null) return double.nan;
    return amount / a * b;
  }
}

final CurrencyService currencyService = CurrencyService();
