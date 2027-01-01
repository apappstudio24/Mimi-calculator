import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HistoryEntry {
  HistoryEntry({required this.expression, required this.result, required this.time});

  final String expression;
  final String result;
  final DateTime time;

  Map<String, Object> toJson() => <String, Object>{
        'e': expression,
        'r': result,
        't': time.millisecondsSinceEpoch,
      };

  static HistoryEntry? fromJson(Object? o) {
    if (o is! Map) return null;
    final Object? e = o['e'];
    final Object? r = o['r'];
    final Object? t = o['t'];
    if (e is! String || r is! String || t is! int) return null;
    return HistoryEntry(expression: e, result: r, time: DateTime.fromMillisecondsSinceEpoch(t));
  }
}

/// The saved list of calculations (newest first).
class HistoryStore extends ChangeNotifier {
  static const String _key = 'history_v1';
  static const int _max = 300;

  final List<HistoryEntry> _items = <HistoryEntry>[];
  SharedPreferences? _prefs;

  List<HistoryEntry> get items => List<HistoryEntry>.unmodifiable(_items);

  Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    _prefs = prefs;
    final String? raw = prefs.getString(_key);
    if (raw == null) return;
    try {
      final Object? data = jsonDecode(raw);
      if (data is List) {
        for (final Object? o in data) {
          final HistoryEntry? e = HistoryEntry.fromJson(o);
          if (e != null) _items.add(e);
        }
      }
    } catch (_) {
      _items.clear();
    }
  }

  void _save() {
    _prefs?.setString(_key, jsonEncode(_items.map((HistoryEntry e) => e.toJson()).toList()));
  }

  void add(String expression, String result) {
    if (_items.isNotEmpty && _items.first.expression == expression && _items.first.result == result) return;
    _items.insert(0, HistoryEntry(expression: expression, result: result, time: DateTime.now()));
    if (_items.length > _max) _items.removeRange(_max, _items.length);
    _save();
    notifyListeners();
  }

  void remove(HistoryEntry e) {
    _items.remove(e);
    _save();
    notifyListeners();
  }

  void clear() {
    _items.clear();
    _save();
    notifyListeners();
  }
}

final HistoryStore historyStore = HistoryStore();
