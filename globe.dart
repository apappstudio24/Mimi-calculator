import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/land_data.dart';

/// All land points of the map, prepared once so drawing is quick.
class _LandPoints {
  _LandPoints() {
    final List<double> lons = <double>[];
    final List<double> lats = <double>[];
    for (int r = 0; r < kLandRows.length; r++) {
      final String row = kLandRows[r];
      final double lat = 90 - (r + 0.5) * 2.5;
      for (int i = 0; i < row.length; i++) {
        final int nibble = int.parse(row[i], radix: 16);
        for (int b = 0; b < 4; b++) {
          if ((nibble >> (3 - b)) & 1 == 1) {
            final int col = i * 4 + b;
            lons.add((-180 + (col + 0.5) * 2.5) * math.pi / 180);
            lats.add(lat * math.pi / 180);
          }
        }
      }
    }
    lon = lons;
    latSin = <double>[for (final double l in lats) math.sin(l)];
    latCos = <double>[for (final double l in lats) math.cos(l)];
  }

  late final List<double> lon;
  late final List<double> latSin;
  late final List<double> latCos;
}

final _LandPoints _land = _LandPoints();

/// A marker on the globe.
class GlobePin {
  const GlobePin(this.lat, this.lon, this.color, this.label);

  final double lat;
  final double lon;
  final Color color;
  final String label;
}

/// Round dotted world map. [lon0] and [lat0] (degrees) is the point that is
/// facing the viewer.
class Globe extends StatelessWidget {
  const Globe({
    super.key,
    required this.lon0,
    required this.lat0,
    required this.pins,
    required this.dotColor,
    required this.sphereColor,
    required this.glowColor,
    required this.textColor,
    this.size = 300,
  });

  final double lon0;
  final double lat0;
  final List<GlobePin> pins;
  final Color dotColor;
  final Color sphereColor;
  final Color glowColor;
  final Color textColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(size, size), painter: _GlobePainter(this));
  }
}

class _GlobePainter extends CustomPainter {
  _GlobePainter(this.g);

  final Globe g;

  /// Returns x, y on the globe and how much the point faces the viewer.
  List<double> _project(double latRad, double lonRad, double r, Offset c) {
    final double l0 = g.lon0 * math.pi / 180;
    final double p0 = g.lat0 * math.pi / 180;
    final double dl = lonRad - l0;
    final double cosC = math.sin(p0) * math.sin(latRad) + math.cos(p0) * math.cos(latRad) * math.cos(dl);
    final double x = r * math.cos(latRad) * math.sin(dl);
    final double y = r * (math.cos(p0) * math.sin(latRad) - math.sin(p0) * math.cos(latRad) * math.cos(dl));
    return <double>[c.dx + x, c.dy - y, cosC];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.height / 2);
    final double r = size.width / 2 - 14;

    canvas.drawCircle(
      c,
      r + 10,
      Paint()
        ..color = g.glowColor.withAlpha(70)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.4),
          radius: 1.0,
          colors: <Color>[Color.lerp(g.sphereColor, Colors.white, 0.12) ?? g.sphereColor, g.sphereColor, Color.lerp(g.sphereColor, Colors.black, 0.45) ?? g.sphereColor],
          stops: const <double>[0, 0.55, 1],
        ).createShader(Rect.fromCircle(center: c, radius: r)),
    );

    final double l0 = g.lon0 * math.pi / 180;
    final double p0 = g.lat0 * math.pi / 180;
    final double sinP0 = math.sin(p0);
    final double cosP0 = math.cos(p0);
    final Paint dot = Paint();
    final int n = _land.lon.length;
    for (int i = 0; i < n; i++) {
      final double dl = _land.lon[i] - l0;
      final double cosC = sinP0 * _land.latSin[i] + cosP0 * _land.latCos[i] * math.cos(dl);
      if (cosC <= 0.03) continue;
      final double x = r * _land.latCos[i] * math.sin(dl);
      final double y = r * (cosP0 * _land.latSin[i] - sinP0 * _land.latCos[i] * math.cos(dl));
      dot.color = g.dotColor.withAlpha((70 + 185 * cosC).round().clamp(0, 255));
      canvas.drawCircle(Offset(c.dx + x, c.dy - y), 0.7 + 1.5 * cosC, dot);
    }

    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = g.dotColor.withAlpha(40),
    );

    // Dashed line between the first two pins.
    final List<List<double>> pts = <List<double>>[];
    for (final GlobePin p in g.pins) {
      pts.add(_project(p.lat * math.pi / 180, p.lon * math.pi / 180, r, c));
    }
    if (pts.length >= 2 && pts[0][2] > 0 && pts[1][2] > 0) {
      final Offset a = Offset(pts[0][0], pts[0][1]);
      final Offset b = Offset(pts[1][0], pts[1][1]);
      final Offset mid = Offset.lerp(a, b, 0.5)!;
      final Offset away = (mid - c);
      final Offset ctrl = mid + (away.distance == 0 ? Offset.zero : away / away.distance * ((a - b).distance * 0.25));
      final Path path = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(ctrl.dx, ctrl.dy, b.dx, b.dy);
      for (final m in path.computeMetrics()) {
        double d = 0;
        while (d < m.length) {
          canvas.drawPath(
            m.extractPath(d, math.min(d + 5, m.length)),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6
              ..strokeCap = StrokeCap.round
              ..color = g.pins[1].color.withAlpha(200),
          );
          d += 10;
        }
      }
    }

    for (int i = 0; i < g.pins.length; i++) {
      final List<double> p = pts[i];
      if (p[2] <= 0.02) continue;
      final Offset o = Offset(p[0], p[1]);
      final Color col = g.pins[i].color;
      canvas.drawCircle(o, 15, Paint()..color = col.withAlpha(50));
      canvas.drawCircle(o, 9, Paint()..color = col.withAlpha(110));
      canvas.drawCircle(o, 4.5, Paint()..color = col);
      final TextPainter tp = TextPainter(
        text: TextSpan(text: g.pins[i].label, style: TextStyle(color: g.textColor, fontSize: 12, fontWeight: FontWeight.w600)),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();
      final double tx = (o.dx - tp.width / 2).clamp(2.0, size.width - tp.width - 2).toDouble();
      tp.paint(canvas, Offset(tx, o.dy - 30));
    }
  }

  @override
  bool shouldRepaint(covariant _GlobePainter old) => true;
}
