import 'dart:async';

import 'package:flutter/material.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;

import 'app.dart';
import 'calc/history_store.dart';
import 'core/ads.dart';
import 'core/currency_service.dart';
import 'core/settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initSettings();
  try {
    tzdata.initializeTimeZones();
  } catch (e) {
    debugPrint('Time zones could not be loaded: $e');
  }
  await historyStore.load();
  await currencyService.load();
  runApp(const MimiApp());
  // These run after the first screen is visible, so the app opens quickly.
  unawaited(initAds());
  unawaited(currencyService.refresh());
}
