import 'dart:async';

import 'package:flutter/material.dart';
import 'package:timezone/timezone.dart' as tz;

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/tz_data.dart';
import '../widgets/globe.dart';
import '../widgets/keyboard.dart';
import '../widgets/ui.dart';

/// A round globe that turns to the chosen country, with the local time of
/// two places.
class TimeZonePage extends StatefulWidget {
  const TimeZonePage({super.key});

  @override
  State<TimeZonePage> createState() => _TimeZonePageState();
}

class _TimeZonePageState extends State<TimeZonePage> with FormMixin<TimeZonePage>, SingleTickerProviderStateMixin {
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));
  Timer? _clock;
  int _from = 0;
  int _to = 27; // Japan
  double _lonA = 80;
  double _latA = 12;
  double _lonB = 80;
  double _latB = 12;

  @override
  void initState() {
    super.initState();
    _lonA = kPlaces[_from].lon;
    _latA = kPlaces[_from].lat * 0.6;
    _spinTo(kPlaces[_to]);
    _clock = Timer.periodic(const Duration(seconds: 20), (Timer _) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    _spin.dispose();
    super.dispose();
  }

  double get _lon {
    final double e = Curves.easeInOutCubic.transform(_spin.value);
    return _lonA + (_lonB - _lonA) * e;
  }

  double get _lat {
    final double e = Curves.easeInOutCubic.transform(_spin.value);
    return _latA + (_latB - _latA) * e;
  }

  /// Turns the globe once around and stops on the place.
  void _spinTo(Place p) {
    final double current = _spin.isAnimating || _spin.value > 0 ? _lon : _lonA;
    final double currentLat = _spin.isAnimating || _spin.value > 0 ? _lat : _latA;
    double delta = (p.lon - current) % 360;
    if (delta > 180) delta -= 360;
    final double dir = delta >= 0 ? 1 : -1;
    _lonA = current;
    _latA = currentLat;
    _lonB = current + delta + 360 * dir;
    _latB = (p.lat * 0.6).clamp(-25.0, 45.0).toDouble();
    _spin.forward(from: 0);
  }

  tz.Location _loc(String zone) {
    try {
      return tz.getLocation(zone);
    } catch (_) {
      return tz.getLocation('UTC');
    }
  }

  String _clock12(tz.TZDateTime d) {
    final int h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    return '$h:${d.minute.toString().padLeft(2, '0')} ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  String _offset(Duration o) {
    final int mins = o.inMinutes;
    final String sign = mins < 0 ? '-' : '+';
    final int a = mins.abs();
    final int h = a ~/ 60;
    final int m = a % 60;
    return 'UTC$sign$h${m == 0 ? '' : ':${m.toString().padLeft(2, '0')}'}';
  }

  String _dayLine(tz.TZDateTime d) {
    const List<String> days = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const List<String> months = <String>['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${days[(d.weekday - 1) % 7]}, ${d.day} ${months[(d.month - 1) % 12]} ${d.year}';
  }

  Future<void> _choose(bool first) async {
    final int? r = await pickFromList(
      context,
      title: t('select_place'),
      items: <String>[for (final Place p in kPlaces) p.label],
      selected: first ? _from : _to,
    );
    if (r == null) return;
    setState(() {
      if (first) {
        _from = r;
      } else {
        _to = r;
        _spinTo(kPlaces[r]);
      }
    });
  }

  Widget _timeCard(MimiColors c, int index, bool first, tz.TZDateTime now, Color color, {String? extra}) {
    final Place p = kPlaces[index];
    return AppCard(
      borderColor: first ? null : c.accent,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('${p.label} (${_offset(now.timeZoneOffset)})', style: TextStyle(color: c.muted, fontSize: 12)),
                const SizedBox(height: 2),
                Text(_clock12(now), style: TextStyle(color: color, fontSize: 32, fontWeight: FontWeight.w300)),
                Text(extra ?? _dayLine(now), style: TextStyle(color: c.muted, fontSize: 12)),
              ],
            ),
          ),
          Tap(
            onTap: () => _choose(first),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Row(
                children: <Widget>[
                  Text(t('change'), style: TextStyle(color: c.accentText, fontSize: 14, fontWeight: FontWeight.w600)),
                  Icon(Icons.keyboard_arrow_down_rounded, color: c.accentText, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final Place a = kPlaces[_from];
    final Place b = kPlaces[_to];
    final tz.TZDateTime nowA = tz.TZDateTime.now(_loc(a.zone));
    final tz.TZDateTime nowB = tz.TZDateTime.now(_loc(b.zone));
    final int diffMin = nowB.timeZoneOffset.inMinutes - nowA.timeZoneOffset.inMinutes;
    String diffText;
    if (diffMin == 0) {
      diffText = t('same_time');
    } else {
      final int am = diffMin.abs();
      final String dur = '${am ~/ 60} h${am % 60 == 0 ? '' : ' ${am % 60} m'}';
      diffText = diffMin > 0 ? '$dur ${t('ahead')}' : '$dur ${t('behind')}';
    }
    final DateTime da = DateTime(nowA.year, nowA.month, nowA.day);
    final DateTime db = DateTime(nowB.year, nowB.month, nowB.day);
    final int dayShift = db.difference(da).inDays;
    final String dayNote = dayShift == 0 ? '' : (dayShift > 0 ? ' · ${t('next_day')}' : ' · ${t('previous_day')}');
    return FormScaffold(
      title: t('c_timezone'),
      kb: kb,
      order: const <NumController>[],
      children: <Widget>[
        Center(
          child: AnimatedBuilder(
            animation: _spin,
            builder: (BuildContext context, Widget? _) {
              final double w = MediaQuery.of(context).size.width;
              final double size = (w < 360 ? w - 40 : 320).clamp(220.0, 340.0).toDouble();
              return Globe(
                size: size,
                lon0: _lon,
                lat0: _lat,
                dotColor: c.isDark ? const Color(0xFFE9ECF2) : const Color(0xFF3A4254),
                sphereColor: c.isDark ? const Color(0xFF12131F) : const Color(0xFFE8EBF3),
                glowColor: c.accent,
                textColor: c.text,
                pins: <GlobePin>[
                  GlobePin(a.lat, a.lon, const Color(0xFF19D3C5), a.city),
                  GlobePin(b.lat, b.lon, c.accent, b.city),
                ],
              );
            },
          ),
        ),
        Center(child: Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(t('globe_note'), textAlign: TextAlign.center, style: TextStyle(color: c.muted, fontSize: 12)))),
        _timeCard(c, _from, true, nowA, c.text),
        _timeCard(c, _to, false, nowB, c.accentText, extra: '${_dayLine(nowB)}$dayNote · $diffText'),
      ],
    );
  }
}
