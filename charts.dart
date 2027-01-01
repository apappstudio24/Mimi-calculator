import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/format.dart';

void _text(
  Canvas canvas,
  String s,
  Offset o,
  TextStyle style, {
  TextAlign align = TextAlign.left,
  double maxWidth = double.infinity,
}) {
  final TextPainter tp = TextPainter(
    text: TextSpan(text: s, style: style),
    textAlign: align,
    textDirection: TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: maxWidth);
  Offset p = o;
  if (align == TextAlign.center) {
    p = o - Offset(tp.width / 2, 0);
  } else if (align == TextAlign.right) {
    p = o - Offset(tp.width, 0);
  }
  tp.paint(canvas, p);
}

double _niceMax(double m) {
  if (m <= 0) return 4;
  final double raw = m / 4;
  final double mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  for (final double f in <double>[1, 1.5, 2, 2.5, 3, 4, 5, 6, 7.5, 10]) {
    if (f * mag * 4 >= m) return f * mag * 4;
  }
  return 10 * mag * 4;
}

/// Round chart with colored parts (a donut).
class PieChart extends StatelessWidget {
  const PieChart({super.key, required this.values, required this.colors, this.size = 110, this.track});

  final List<double> values;
  final List<Color> colors;
  final double size;
  final Color? track;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _PiePainter(values, colors, track ?? Colors.transparent),
    );
  }
}

class _PiePainter extends CustomPainter {
  _PiePainter(this.values, this.colors, this.track);

  final List<double> values;
  final List<Color> colors;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final double stroke = size.width * 0.2;
    final Rect rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    final Paint p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final double total = values.fold<double>(0, (double a, double b) => a + (b > 0 ? b : 0));
    if (total <= 0) {
      p.color = track;
      canvas.drawArc(rect, 0, math.pi * 2, false, p);
      return;
    }
    int shown = 0;
    for (final double v in values) {
      if (v > 0) shown++;
    }
    double start = -math.pi / 2;
    for (int i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;
      final double sweep = values[i] / total * math.pi * 2;
      p.color = colors[i % colors.length];
      final double gap = shown > 1 ? 0.035 : 0;
      canvas.drawArc(rect, start + gap / 2, math.max(0.001, sweep - gap), false, p);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _PiePainter old) => old.values != values || old.colors != colors;
}

/// Bars with two stacked parts for each year.
class StackedBars extends StatelessWidget {
  const StackedBars({
    super.key,
    required this.bottom,
    required this.top,
    required this.bottomColor,
    required this.topColor,
    required this.labels,
    required this.textColor,
    required this.gridColor,
    this.prefix = '',
    this.height = 220,
  });

  final List<double> bottom;
  final List<double> top;
  final Color bottomColor;
  final Color topColor;
  final List<String> labels;
  final Color textColor;
  final Color gridColor;
  final String prefix;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(double.infinity, height),
      painter: _BarsPainter(this),
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.w);

  final StackedBars w;

  @override
  void paint(Canvas canvas, Size size) {
    final int n = w.bottom.length;
    if (n == 0) return;
    const double left = 46, right = 4, topPad = 10, bottomPad = 24;
    final double pw = size.width - left - right;
    final double ph = size.height - topPad - bottomPad;
    double maxV = 0;
    for (int i = 0; i < n; i++) {
      maxV = math.max(maxV, w.bottom[i] + w.top[i]);
    }
    final double ymax = _niceMax(maxV);
    final TextStyle ts = TextStyle(color: w.textColor, fontSize: 10);
    final Paint grid = Paint()
      ..color = w.gridColor
      ..strokeWidth = 1;
    for (int i = 0; i <= 4; i++) {
      final double y = topPad + ph - ph * i / 4;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), grid);
      final double v = ymax * i / 4;
      final String label = v == 0 ? '0' : '${w.prefix}${compactNumber(v)}';
      _text(canvas, label, Offset(left - 6, y - 6), ts, align: TextAlign.right);
    }
    final double slot = pw / n;
    final double bw = math.min(34, slot * 0.62);
    final int step = (n / 7).ceil();
    for (int i = 0; i < n; i++) {
      final double x = left + slot * i + (slot - bw) / 2;
      final double hb = ph * w.bottom[i] / ymax;
      final double ht = ph * w.top[i] / ymax;
      final double yb = topPad + ph - hb;
      final Paint pb = Paint()..color = w.bottomColor;
      final Paint pt = Paint()..color = w.topColor;
      canvas.drawRect(Rect.fromLTWH(x, yb, bw, hb), pb);
      if (ht > 0.5) {
        final RRect r = RRect.fromRectAndCorners(
          Rect.fromLTWH(x, yb - ht, bw, ht),
          topLeft: Radius.circular(math.min(6, ht)),
          topRight: Radius.circular(math.min(6, ht)),
        );
        canvas.drawRRect(r, pt);
      }
      if (i % step == 0 && i < w.labels.length) {
        _text(canvas, w.labels[i], Offset(x + bw / 2, size.height - 16), ts, align: TextAlign.center);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BarsPainter old) => true;
}

/// Speedometer.
class Gauge extends StatelessWidget {
  const Gauge({
    super.key,
    required this.fraction,
    required this.color,
    required this.trackColor,
    required this.textColor,
    this.size = 200,
    this.child,
  });

  final double fraction;
  final Color color;
  final Color trackColor;
  final Color textColor;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.78,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          CustomPaint(size: Size(size, size * 0.78), painter: _GaugePainter(fraction.clamp(0.0, 1.0), color, trackColor, textColor)),
          if (child != null) Positioned(bottom: size * 0.06, child: child!),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter(this.f, this.color, this.track, this.tick);

  final double f;
  final Color color;
  final Color track;
  final Color tick;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = Offset(size.width / 2, size.width / 2);
    final double r = size.width / 2 - 14;
    final double start = math.pi * 0.8;
    final double sweep = math.pi * 1.4;
    final Rect rect = Rect.fromCircle(center: c, radius: r);
    final Paint base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..color = track;
    canvas.drawArc(rect, start, sweep, false, base);
    final Paint val = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..color = color;
    canvas.drawArc(rect, start, math.max(0.001, sweep * f), false, val);
    final Paint tp = Paint()
      ..color = tick.withAlpha(120)
      ..strokeWidth = 1.5;
    for (int i = 0; i <= 14; i++) {
      final double a = start + sweep * i / 14;
      final double r1 = r - 18;
      final double r2 = r - (i % 7 == 0 ? 30 : 25);
      canvas.drawLine(c + Offset(math.cos(a), math.sin(a)) * r1, c + Offset(math.cos(a), math.sin(a)) * r2, tp);
    }
    final double na = start + sweep * f;
    final Paint np = Paint()
      ..color = tick
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(c, c + Offset(math.cos(na), math.sin(na)) * (r - 36), np);
    canvas.drawCircle(c, 7, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _GaugePainter old) => old.f != f || old.color != color;
}

// ---------------------------------------------------------------- body

// Right half of the body outline. Each row: [command, x, y, (x2, y2, x3, y3)].
// Command 0 = move, 1 = line, 2 = curve.
const List<List<double>> _half = <List<double>>[
  <double>[0, 0, 54],
  <double>[1, 9, 54],
  <double>[1, 9, 66],
  <double>[2, 14, 70, 30, 70, 44, 74],
  <double>[2, 52, 76, 56, 84, 56, 96],
  <double>[2, 58, 120, 58, 140, 59, 152],
  <double>[2, 60, 175, 63, 200, 64, 214],
  <double>[2, 66, 222, 66, 236, 60, 244],
  <double>[2, 56, 238, 54, 228, 53, 216],
  <double>[2, 51, 195, 48, 170, 46, 150],
  <double>[2, 45, 130, 43, 112, 40, 100],
  <double>[2, 36, 112, 30, 128, 28, 142],
  <double>[2, 27, 156, 33, 170, 36, 186],
  <double>[2, 38, 205, 36, 235, 33, 258],
  <double>[2, 31, 275, 29, 288, 28, 296],
  <double>[2, 31, 312, 33, 330, 28, 345],
  <double>[2, 24, 358, 20, 368, 18, 380],
  <double>[2, 18, 388, 22, 395, 30, 399],
  <double>[1, 30, 403],
  <double>[1, 4, 403],
  <double>[2, 3, 396, 5, 388, 6, 380],
  <double>[2, 6, 360, 8, 340, 10, 322],
  <double>[2, 10, 308, 8, 298, 9, 290],
  <double>[2, 7, 270, 5, 240, 4, 214],
  <double>[2, 3, 200, 2, 192, 0, 188],
];

Path _bodyPath(double sign, double scale, Offset origin, double widthFactor) {
  final Path p = Path();
  Offset pt(double x, double y) => Offset(origin.dx + sign * x * scale * widthFactor, origin.dy + y * scale);
  for (final List<double> c in _half) {
    if (c[0] == 0) {
      final Offset o = pt(c[1], c[2]);
      p.moveTo(o.dx, o.dy);
    } else if (c[0] == 1) {
      final Offset o = pt(c[1], c[2]);
      p.lineTo(o.dx, o.dy);
    } else {
      final Offset a = pt(c[1], c[2]);
      final Offset b = pt(c[3], c[4]);
      final Offset d = pt(c[5], c[6]);
      p.cubicTo(a.dx, a.dy, b.dx, b.dy, d.dx, d.dy);
    }
  }
  p.close();
  return p;
}

/// Human body with the BMI result: outline in one color, body in another,
/// and pointers on the right side.
class BodyFigure extends StatelessWidget {
  const BodyFigure({
    super.key,
    required this.fill,
    required this.outline,
    required this.widthFactor,
    required this.textColor,
    required this.mutedColor,
    required this.pointerColor,
    required this.heightLabel,
    required this.weightTitle,
    required this.weightLabel,
    required this.bmiTitle,
    required this.bmiLabel,
    required this.rangeTitle,
    required this.rangeLabel,
    this.height = 330,
  });

  final Color fill;
  final Color outline;
  final double widthFactor;
  final Color textColor;
  final Color mutedColor;
  final Color pointerColor;
  final String heightLabel;
  final String weightTitle;
  final String weightLabel;
  final String bmiTitle;
  final String bmiLabel;
  final String rangeTitle;
  final String rangeLabel;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(double.infinity, height), painter: _BodyPainter(this));
  }
}

class _BodyPainter extends CustomPainter {
  _BodyPainter(this.w);

  final BodyFigure w;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.height * 0.97 / 410;
    final double cx = size.width * 0.38;
    final Offset origin = Offset(cx, size.height * 0.015);
    final Path body = Path()
      ..addPath(_bodyPath(1, s, origin, w.widthFactor), Offset.zero)
      ..addPath(_bodyPath(-1, s, origin, w.widthFactor), Offset.zero);
    final Rect head = Rect.fromCenter(center: origin + Offset(0, 30 * s), width: 39 * s, height: 50 * s);
    body.addOval(head);

    final Paint glow = Paint()
      ..color = w.outline.withAlpha(110)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawPath(body, glow);
    final Paint line = Paint()
      ..color = w.outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(body, line);
    final Paint fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[Color.lerp(w.fill, Colors.white, 0.25) ?? w.fill, w.fill, Color.lerp(w.fill, Colors.black, 0.2) ?? w.fill],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(body, fillPaint);

    // Height line on the left.
    final double lx = math.max(14, cx - 78 * s * w.widthFactor - 26);
    final Paint dim = Paint()
      ..color = w.mutedColor
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(lx, origin.dy + 5 * s), Offset(lx, origin.dy + 403 * s), dim);
    canvas.drawLine(Offset(lx - 6, origin.dy + 5 * s), Offset(lx + 6, origin.dy + 5 * s), dim);
    canvas.drawLine(Offset(lx - 6, origin.dy + 403 * s), Offset(lx + 6, origin.dy + 403 * s), dim);
    canvas.save();
    canvas.translate(lx - 8, origin.dy + 204 * s);
    canvas.rotate(-math.pi / 2);
    _text(canvas, w.heightLabel, Offset.zero, TextStyle(color: w.textColor, fontSize: 12, fontWeight: FontWeight.w600), align: TextAlign.center);
    canvas.restore();

    // Pointers on the right.
    final double labelX = math.min(size.width - 104, cx + 78 * s * w.widthFactor + 26);
    final Paint ptr = Paint()
      ..color = w.pointerColor
      ..strokeWidth = 1.5;
    void pointer(double bx, double by, double ly, String title, String value) {
      final Offset a = Offset(origin.dx + bx * s * w.widthFactor, origin.dy + by * s);
      final Offset b = Offset(labelX - 4, origin.dy + ly * s);
      canvas.drawCircle(a, 3.5, Paint()..color = w.pointerColor);
      canvas.drawLine(a, Offset(b.dx - 6, a.dy), ptr);
      canvas.drawLine(Offset(b.dx - 6, a.dy), b, ptr);
      canvas.drawLine(b, Offset(size.width - 4, b.dy), ptr);
      _text(canvas, title, Offset(labelX, b.dy - 30), TextStyle(color: w.textColor, fontSize: 12, fontWeight: FontWeight.w600), maxWidth: size.width - labelX - 4);
      _text(canvas, value, Offset(labelX, b.dy - 15), TextStyle(color: w.mutedColor, fontSize: 11), maxWidth: size.width - labelX - 4);
    }

    pointer(26, 110, 92, w.weightTitle, w.weightLabel);
    pointer(14, 150, 172, w.bmiTitle, w.bmiLabel);
    pointer(24, 300, 322, w.rangeTitle, w.rangeLabel);
  }

  @override
  bool shouldRepaint(covariant _BodyPainter old) => true;
}

// --------------------------------------------------------------- water

/// Glass of water that is filled up to [fraction].
class WaterGlass extends StatelessWidget {
  const WaterGlass({super.key, required this.fraction, required this.water, required this.glass, this.height = 190});

  final double fraction;
  final Color water;
  final Color glass;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(height * 0.72, height), painter: _GlassPainter(fraction.clamp(0.0, 1.0), water, glass));
  }
}

class _GlassPainter extends CustomPainter {
  _GlassPainter(this.f, this.water, this.glass);

  final double f;
  final Color water;
  final Color glass;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final Path outline = Path()
      ..moveTo(w * 0.06, h * 0.04)
      ..lineTo(w * 0.94, h * 0.04)
      ..lineTo(w * 0.80, h * 0.96)
      ..quadraticBezierTo(w * 0.79, h, w * 0.72, h)
      ..lineTo(w * 0.28, h)
      ..quadraticBezierTo(w * 0.21, h, w * 0.20, h * 0.96)
      ..close();
    canvas.save();
    canvas.clipPath(outline);
    final double top = h * 0.04 + (h * 0.92) * (1 - f);
    final Path wave = Path()..moveTo(0, h);
    wave.lineTo(0, top);
    for (double x = 0; x <= w; x += 2) {
      wave.lineTo(x, top + math.sin(x / w * math.pi * 3) * 3);
    }
    wave.lineTo(w, h);
    wave.close();
    canvas.drawPath(
      wave,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[water, Color.lerp(water, Colors.black, 0.25) ?? water],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    canvas.restore();
    canvas.drawPath(
      outline,
      Paint()
        ..color = glass
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _GlassPainter old) => old.f != f || old.water != water;
}

// --------------------------------------------------------- thermometer

/// Thermometer that is filled according to [fraction] (0 to 1).
class Thermometer extends StatelessWidget {
  const Thermometer({super.key, required this.fraction, required this.mercury, required this.outline, this.height = 150});

  final double fraction;
  final Color mercury;
  final Color outline;
  final double height;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size(height * 0.34, height), painter: _ThermoPainter(fraction.clamp(0.0, 1.0), mercury, outline));
  }
}

class _ThermoPainter extends CustomPainter {
  _ThermoPainter(this.f, this.mercury, this.outline);

  final double f;
  final Color mercury;
  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;
    final double r = w * 0.36;
    final double tubeW = w * 0.34;
    final Offset bulb = Offset(w / 2, h - r - 2);
    final Paint line = Paint()
      ..color = outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    final Path body = Path()
      ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w / 2 - tubeW / 2, 2, tubeW, h - r * 1.6), Radius.circular(tubeW / 2)))
      ..addOval(Rect.fromCircle(center: bulb, radius: r));
    canvas.drawPath(body, line);
    final Paint fill = Paint()..color = mercury;
    canvas.drawCircle(bulb, r - 4, fill);
    final double tubeTop = 10;
    final double tubeBottom = bulb.dy;
    final double y = tubeBottom - (tubeBottom - tubeTop) * f;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTRB(w / 2 - tubeW / 2 + 4, y, w / 2 + tubeW / 2 - 4, tubeBottom), Radius.circular(tubeW / 2)), fill);
    final Paint tick = Paint()
      ..color = outline.withAlpha(150)
      ..strokeWidth = 1.5;
    for (int i = 0; i < 6; i++) {
      final double ty = tubeTop + (tubeBottom - tubeTop - 12) * i / 5;
      canvas.drawLine(Offset(w / 2 + tubeW / 2 + 4, ty), Offset(w / 2 + tubeW / 2 + (i % 5 == 0 ? 12 : 8), ty), tick);
    }
  }

  @override
  bool shouldRepaint(covariant _ThermoPainter old) => old.f != f || old.mercury != mercury;
}
