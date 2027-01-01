import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../widgets/charts.dart';
import '../widgets/composite.dart';
import '../widgets/keyboard.dart';
import '../widgets/ui.dart';

const Color _blue = Color(0xFF4DA3FF);
const Color _green = Color(0xFF2ECC71);
const Color _amber = Color(0xFFFFB020);
const Color _red = Color(0xFFFF5A4D);
const Color _teal = Color(0xFF19D3C5);

// ------------------------------------------------------------------ BMI

class BmiPage extends StatefulWidget {
  const BmiPage({super.key});

  @override
  State<BmiPage> createState() => _BmiPageState();
}

class _BmiPageState extends State<BmiPage> with FormMixin<BmiPage> {
  late final NumController _cm = numCtl('', decimals: 1, maxInt: 3);
  late final NumController _kg = numCtl('', decimals: 1, maxInt: 3);
  late final NumController _ft = numCtl('', decimals: 0, maxInt: 1);
  late final NumController _inch = numCtl('', decimals: 1, maxInt: 2);
  late final NumController _lb = numCtl('', decimals: 1, maxInt: 3);
  int _units = 0; // 0 metric, 1 imperial

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final List<NumController> order = _units == 0 ? <NumController>[_cm, _kg] : <NumController>[_ft, _inch, _lb];
    final List<Widget> out = <Widget>[
      ChipsRow(labels: const <String>['metric', 'imperial'], selected: _units, onChanged: (int i) => setState(() => _units = i)),
      if (_units == 0) ...<Widget>[
        NumField(controller: _cm, kb: kb, label: t('height'), suffix: 'cm'),
        NumField(controller: _kg, kb: kb, label: t('weight'), suffix: 'kg'),
      ] else ...<Widget>[
        Row(children: <Widget>[
          Expanded(child: NumField(controller: _ft, kb: kb, label: t('height'), suffix: 'ft')),
          const SizedBox(width: 8),
          Expanded(child: NumField(controller: _inch, kb: kb, label: t('height'), suffix: 'in')),
        ]),
        NumField(controller: _lb, kb: kb, label: t('weight'), suffix: 'lb'),
      ],
    ];
    if (submitted) {
      double? heightCm;
      double? weightKg;
      if (_units == 0) {
        heightCm = _cm.value;
        weightKg = _kg.value;
      } else {
        final double? ft = _ft.value ?? 0;
        final double? inch = _inch.value ?? 0;
        final double? lb = _lb.value;
        heightCm = ft == null || inch == null ? null : (ft * 12 + inch) * 2.54;
        weightKg = lb == null ? null : lb * 0.45359237;
      }
      if (heightCm == null || weightKg == null || heightCm < 50 || heightCm > 260 || weightKg < 10 || weightKg > 500) {
        out.add(HintCard(text: t('check_values')));
      } else {
        final double hm = heightCm / 100;
        final double bmi = weightKg / (hm * hm);
        Color col;
        String cat;
        if (bmi < 18.5) {
          col = _blue;
          cat = t('underweight');
        } else if (bmi < 25) {
          col = _green;
          cat = t('normal');
        } else if (bmi < 30) {
          col = _amber;
          cat = t('overweight');
        } else {
          col = _red;
          cat = t('obese');
        }
        final double lo = 18.5 * hm * hm;
        final double hi = 24.9 * hm * hm;
        final double wf = (bmi < 22 ? 0.8 + (bmi.clamp(15, 22) - 15) / 7 * 0.2 : 1.0 + (bmi.clamp(22, 40) - 22) / 18 * 0.4).toDouble();
        final double marker = ((bmi - 15) / 25).clamp(0.0, 1.0).toDouble();
        final bool imp = _units == 1;
        out.addAll(<Widget>[
          AppCard(
            child: Column(
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    Text(formatNumber(bmi, maxDecimals: 1), style: TextStyle(color: col, fontSize: 44, fontWeight: FontWeight.w300)),
                    const SizedBox(width: 12),
                    Text(cat, style: TextStyle(color: col, fontSize: 18, fontWeight: FontWeight.w600)),
                  ],
                ),
                BodyFigure(
                  fill: col,
                  outline: _teal,
                  widthFactor: wf,
                  textColor: c.text,
                  mutedColor: c.muted,
                  pointerColor: c.accent,
                  heightLabel: imp ? '${formatNumber(heightCm / 2.54, maxDecimals: 1)} in' : '${formatNumber(heightCm, maxDecimals: 1)} cm',
                  weightTitle: t('weight'),
                  weightLabel: imp ? '${formatNumber(weightKg / 0.45359237, maxDecimals: 1)} lb' : '${formatNumber(weightKg, maxDecimals: 1)} kg',
                  bmiTitle: 'BMI ${formatNumber(bmi, maxDecimals: 1)}',
                  bmiLabel: cat,
                  rangeTitle: t('healthy_range'),
                  rangeLabel: imp
                      ? '${formatNumber(lo / 0.45359237, maxDecimals: 0)}–${formatNumber(hi / 0.45359237, maxDecimals: 0)} lb'
                      : '${formatNumber(lo, maxDecimals: 1)}–${formatNumber(hi, maxDecimals: 1)} kg',
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(5),
                  child: Row(
                    children: <Widget>[
                      Expanded(flex: 35, child: Container(height: 9, color: _blue)),
                      Expanded(flex: 65, child: Container(height: 9, color: _green)),
                      Expanded(flex: 50, child: Container(height: 9, color: _amber)),
                      Expanded(flex: 100, child: Container(height: 9, color: _red)),
                    ],
                  ),
                ),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints box) {
                    return SizedBox(
                      height: 14,
                      child: Stack(
                        children: <Widget>[
                          Positioned(left: (box.maxWidth - 2) * marker, top: 2, child: Container(width: 2, height: 10, color: c.text)),
                        ],
                      ),
                    );
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(t('underweight'), style: TextStyle(color: c.muted, fontSize: 10)),
                    Text(t('normal'), style: TextStyle(color: c.muted, fontSize: 10)),
                    Text(t('overweight'), style: TextStyle(color: c.muted, fontSize: 10)),
                    Text(t('obese'), style: TextStyle(color: c.muted, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
          Disclaimer(text: t('health_note')),
        ]);
      }
    }
    return FormScaffold(title: t('c_bmi'), kb: kb, order: order, children: out);
  }
}

// -------------------------------------------------------------- calories

class CaloriePage extends StatefulWidget {
  const CaloriePage({super.key});

  @override
  State<CaloriePage> createState() => _CaloriePageState();
}

class _CaloriePageState extends State<CaloriePage> with FormMixin<CaloriePage> {
  late final NumController _age = numCtl('', decimals: 0, maxInt: 3);
  late final NumController _cm = numCtl('', decimals: 1, maxInt: 3);
  late final NumController _kg = numCtl('', decimals: 1, maxInt: 3);
  int _gender = 0;
  int _activity = 1;

  static const List<double> _factors = <double>[1.2, 1.375, 1.55, 1.725, 1.9];
  static const List<String> _acts = <String>['act_sedentary', 'act_light', 'act_moderate', 'act_active', 'act_very'];

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final List<Widget> out = <Widget>[
      ChipsRow(labels: const <String>['male', 'female'], selected: _gender, onChanged: (int i) => setState(() => _gender = i)),
      NumField(controller: _age, kb: kb, label: t('age'), suffix: t('years')),
      NumField(controller: _cm, kb: kb, label: t('height'), suffix: 'cm'),
      NumField(controller: _kg, kb: kb, label: t('weight'), suffix: 'kg'),
      Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(t('activity'), style: TextStyle(color: c.muted, fontSize: 12))),
      ChipsRow(labels: _acts, selected: _activity, onChanged: (int i) => setState(() => _activity = i)),
    ];
    if (submitted) {
      final double? age = _age.value;
      final double? cm = _cm.value;
      final double? kg = _kg.value;
      if (age == null || cm == null || kg == null || age < 10 || age > 120 || cm < 50 || cm > 260 || kg < 10 || kg > 500) {
        out.add(HintCard(text: t('check_values')));
      } else {
        final double bmr = 10 * kg + 6.25 * cm - 5 * age + (_gender == 0 ? 5 : -161);
        final double tdee = bmr * _factors[_activity];
        final double carbs = tdee * 0.5 / 4;
        final double protein = tdee * 0.2 / 4;
        final double fat = tdee * 0.3 / 9;
        out.addAll(<Widget>[
          HeroCard(label: t('daily_calories'), value: '${formatNumber(tdee, maxDecimals: 0)} kcal', sub: t('to_maintain')),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: <Widget>[
                SummaryRow(label: t('bmr'), value: '${formatNumber(bmr, maxDecimals: 0)} kcal'),
                const Hairline(),
                SummaryRow(label: t('to_lose'), value: '${formatNumber(math.max(0, tdee - 500), maxDecimals: 0)} kcal'),
                const Hairline(),
                SummaryRow(label: t('to_gain'), value: '${formatNumber(tdee + 500, maxDecimals: 0)} kcal'),
              ],
            ),
          ),
          SectionTitle(t('macros'), sub: t('macros_note')),
          PieCard(
            labels: <String>[
              '${t('carbs')} ${formatNumber(carbs, maxDecimals: 0)} g',
              '${t('protein')} ${formatNumber(protein, maxDecimals: 0)} g',
              '${t('fat')} ${formatNumber(fat, maxDecimals: 0)} g',
            ],
            values: <double>[50, 20, 30],
            colors: <Color>[c.accent, _teal, _amber],
          ),
          Disclaimer(text: t('health_note')),
        ]);
      }
    }
    return FormScaffold(title: t('c_calorie'), kb: kb, order: <NumController>[_age, _cm, _kg], children: out);
  }
}

// ----------------------------------------------------------------- water

class WaterPage extends StatefulWidget {
  const WaterPage({super.key});

  @override
  State<WaterPage> createState() => _WaterPageState();
}

class _WaterPageState extends State<WaterPage> with FormMixin<WaterPage> {
  late final NumController _kg = numCtl('', decimals: 1, maxInt: 3);
  int _activity = 1;
  int _weather = 0;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final List<Widget> out = <Widget>[
      NumField(controller: _kg, kb: kb, label: t('weight'), suffix: 'kg'),
      Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(t('activity'), style: TextStyle(color: c.muted, fontSize: 12))),
      ChipsRow(labels: const <String>['act_low', 'act_moderate', 'act_high'], selected: _activity, onChanged: (int i) => setState(() => _activity = i)),
      ChipsRow(labels: const <String>['weather_normal', 'weather_hot'], selected: _weather, onChanged: (int i) => setState(() => _weather = i)),
    ];
    if (submitted) {
      final double? kg = _kg.value;
      if (kg == null || kg < 10 || kg > 500) {
        out.add(HintCard(text: t('check_values')));
      } else {
        final double ml = kg * 33 + <double>[0, 350, 700][_activity] + (_weather == 1 ? 500 : 0);
        final int glasses = (ml / 250).ceil();
        out.addAll(<Widget>[
          AppCard(
            child: Row(
              children: <Widget>[
                WaterGlass(fraction: 1, water: const Color(0xFF3D8BFF), glass: c.muted, height: 170),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(t('daily_water'), style: TextStyle(color: c.muted, fontSize: 13)),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('${formatNumber(ml / 1000, maxDecimals: 2)} L', style: TextStyle(color: c.text, fontSize: 38, fontWeight: FontWeight.w300)),
                      ),
                      const SizedBox(height: 6),
                      Text('$glasses ${t('glasses')}', style: TextStyle(color: c.accentText, fontSize: 16, fontWeight: FontWeight.w600)),
                      Text(t('glass_size'), style: TextStyle(color: c.muted, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Disclaimer(text: t('health_note')),
        ]);
      }
    }
    return FormScaffold(title: t('c_water'), kb: kb, order: <NumController>[_kg], children: out);
  }
}

// ---------------------------------------------------------- ideal weight

class IdealWeightPage extends StatefulWidget {
  const IdealWeightPage({super.key});

  @override
  State<IdealWeightPage> createState() => _IdealWeightPageState();
}

class _IdealWeightPageState extends State<IdealWeightPage> with FormMixin<IdealWeightPage> {
  late final NumController _cm = numCtl('', decimals: 1, maxInt: 3);
  int _gender = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> out = <Widget>[
      ChipsRow(labels: const <String>['male', 'female'], selected: _gender, onChanged: (int i) => setState(() => _gender = i)),
      NumField(controller: _cm, kb: kb, label: t('height'), suffix: 'cm'),
    ];
    if (submitted) {
      final double? cm = _cm.value;
      if (cm == null || cm < 100 || cm > 250) {
        out.add(HintCard(text: t('check_values')));
      } else {
        final double inches = math.max(0, cm / 2.54 - 60);
        final bool m = _gender == 0;
        final double devine = (m ? 50 : 45.5) + 2.3 * inches;
        final double robinson = (m ? 52 : 49) + (m ? 1.9 : 1.7) * inches;
        final double miller = (m ? 56.2 : 53.1) + (m ? 1.41 : 1.36) * inches;
        final double hamwi = (m ? 48 : 45.5) + (m ? 2.7 : 2.2) * inches;
        final double avg = (devine + robinson + miller + hamwi) / 4;
        final double hm = cm / 100;
        final double lo = 18.5 * hm * hm;
        final double hi = 24.9 * hm * hm;
        String kg(double v) => '${formatNumber(v, maxDecimals: 1)} kg';
        out.addAll(<Widget>[
          HeroCard(label: t('ideal_weight'), value: kg(avg), sub: '${t('healthy_range')}: ${formatNumber(lo, maxDecimals: 1)}–${formatNumber(hi, maxDecimals: 1)} kg'),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: <Widget>[
                SummaryRow(label: 'Devine', value: kg(devine)),
                const Hairline(),
                SummaryRow(label: 'Robinson', value: kg(robinson)),
                const Hairline(),
                SummaryRow(label: 'Miller', value: kg(miller)),
                const Hairline(),
                SummaryRow(label: 'Hamwi', value: kg(hamwi)),
              ],
            ),
          ),
          Disclaimer(text: t('health_note')),
        ]);
      }
    }
    return FormScaffold(title: t('c_ideal'), kb: kb, order: <NumController>[_cm], children: out);
  }
}

// -------------------------------------------------------------- body fat

class BodyFatPage extends StatefulWidget {
  const BodyFatPage({super.key});

  @override
  State<BodyFatPage> createState() => _BodyFatPageState();
}

class _BodyFatPageState extends State<BodyFatPage> with FormMixin<BodyFatPage> {
  late final NumController _cm = numCtl('', decimals: 1, maxInt: 3);
  late final NumController _neck = numCtl('', decimals: 1, maxInt: 3);
  late final NumController _waist = numCtl('', decimals: 1, maxInt: 3);
  late final NumController _hip = numCtl('', decimals: 1, maxInt: 3);
  int _gender = 0;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final bool male = _gender == 0;
    final List<Widget> out = <Widget>[
      ChipsRow(labels: const <String>['male', 'female'], selected: _gender, onChanged: (int i) => setState(() => _gender = i)),
      NumField(controller: _cm, kb: kb, label: t('height'), suffix: 'cm'),
      NumField(controller: _neck, kb: kb, label: t('neck'), suffix: 'cm'),
      NumField(controller: _waist, kb: kb, label: t('waist'), suffix: 'cm'),
      if (!male) NumField(controller: _hip, kb: kb, label: t('hip'), suffix: 'cm'),
    ];
    if (submitted) {
      final double? h = _cm.value;
      final double? neck = _neck.value;
      final double? waist = _waist.value;
      final double? hip = male ? 0 : _hip.value;
      bool ok = h != null && neck != null && waist != null && hip != null && h > 0 && neck > 0;
      double fat = 0;
      if (ok) {
        final double d = male ? waist - neck : waist + hip - neck;
        if (d <= 0) {
          ok = false;
        } else if (male) {
          fat = 495 / (1.0324 - 0.19077 * (math.log(d) / math.ln10) + 0.15456 * (math.log(h) / math.ln10)) - 450;
        } else {
          fat = 495 / (1.29579 - 0.35004 * (math.log(d) / math.ln10) + 0.221 * (math.log(h) / math.ln10)) - 450;
        }
        if (fat.isNaN || fat < 2 || fat > 70) ok = false;
      }
      if (!ok) {
        out.add(HintCard(text: t('check_values')));
      } else {
        final List<double> limits = male ? <double>[6, 14, 18, 25] : <double>[14, 21, 25, 32];
        String cat;
        Color col;
        if (fat < limits[0]) {
          cat = t('bf_essential');
          col = _blue;
        } else if (fat < limits[1]) {
          cat = t('bf_athlete');
          col = _teal;
        } else if (fat < limits[2]) {
          cat = t('bf_fitness');
          col = _green;
        } else if (fat < limits[3]) {
          cat = t('bf_average');
          col = _amber;
        } else {
          cat = t('bf_obese');
          col = _red;
        }
        out.addAll(<Widget>[
          AppCard(
            child: Center(
              child: Gauge(
                fraction: fat / 50,
                color: col,
                trackColor: c.line,
                textColor: c.text,
                size: 240,
                child: Column(
                  children: <Widget>[
                    Text('${formatNumber(fat, maxDecimals: 1)}%', style: TextStyle(color: c.text, fontSize: 34, fontWeight: FontWeight.w300)),
                    Text(cat, style: TextStyle(color: col, fontSize: 14, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
          Disclaimer(text: t('health_note')),
        ]);
      }
    }
    return FormScaffold(
      title: t('c_bodyfat'),
      kb: kb,
      order: <NumController>[_cm, _neck, _waist, if (!male) _hip],
      children: out,
    );
  }
}

// ------------------------------------------------------------ heart rate

class HeartRatePage extends StatefulWidget {
  const HeartRatePage({super.key});

  @override
  State<HeartRatePage> createState() => _HeartRatePageState();
}

class _HeartRatePageState extends State<HeartRatePage> with FormMixin<HeartRatePage> {
  late final NumController _age = numCtl('', decimals: 0, maxInt: 3);
  late final NumController _rest = numCtl('', decimals: 0, maxInt: 3);

  @override
  Widget build(BuildContext context) {
    final List<Widget> out = <Widget>[
      NumField(controller: _age, kb: kb, label: t('age'), suffix: t('years')),
      NumField(controller: _rest, kb: kb, label: t('resting_hr'), suffix: 'bpm'),
    ];
    if (submitted) {
      final double? age = _age.value;
      final double? rest = _rest.value;
      if (age == null || age < 5 || age > 110 || (rest != null && (rest < 30 || rest > 140))) {
        out.add(HintCard(text: t('check_values')));
      } else {
        final double max = 220 - age;
        final List<double> pct = <double>[0.5, 0.6, 0.7, 0.8, 0.9, 1.0];
        const List<Color> cols = <Color>[_blue, _teal, _green, _amber, _red];
        const List<String> names = <String>['zone_1', 'zone_2', 'zone_3', 'zone_4', 'zone_5'];
        int bpm(double p) => (rest == null ? max * p : rest + (max - rest) * p).round();
        out.addAll(<Widget>[
          HeroCard(label: t('max_hr'), value: '${max.round()} bpm'),
          AppCard(
            child: Column(
              children: <Widget>[
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Row(children: <Widget>[for (int i = 0; i < 5; i++) Expanded(child: Container(height: 12, color: cols[i]))]),
                ),
                const SizedBox(height: 8),
                for (int i = 0; i < 5; i++)
                  SummaryRow(label: t(names[i]), value: '${bpm(pct[i])}–${bpm(pct[i + 1])} bpm', dot: cols[i]),
              ],
            ),
          ),
          Disclaimer(text: t('health_note')),
        ]);
      }
    }
    return FormScaffold(title: t('c_heart'), kb: kb, order: <NumController>[_age, _rest], children: out);
  }
}

// ----------------------------------------------------------------- sleep

class SleepPage extends StatefulWidget {
  const SleepPage({super.key});

  @override
  State<SleepPage> createState() => _SleepPageState();
}

class _SleepPageState extends State<SleepPage> with FormMixin<SleepPage> {
  int _mode = 0; // 0 = I want to wake up at, 1 = I go to bed at
  TimeOfDay _time = const TimeOfDay(hour: 6, minute: 30);

  String _fmt(DateTime d) {
    final int h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final String m = d.minute.toString().padLeft(2, '0');
    return '$h:$m ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  Future<void> _pick() async {
    final TimeOfDay? r = await showTimePicker(
      context: context,
      initialTime: _time,
      initialEntryMode: TimePickerEntryMode.dialOnly,
    );
    if (r != null) setState(() => _time = r);
  }

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final DateTime base = DateTime(2026, 1, 1, _time.hour, _time.minute);
    final List<Widget> rows = <Widget>[];
    for (final int cycles in <int>[6, 5, 4, 3]) {
      final Duration sleep = Duration(minutes: cycles * 90);
      final DateTime t0 = _mode == 0 ? base.subtract(sleep + const Duration(minutes: 15)) : base.add(const Duration(minutes: 15)).add(sleep);
      final bool good = cycles >= 5;
      rows.add(
        AppCard(
          margin: const EdgeInsets.only(bottom: 8),
          borderColor: good ? _green : null,
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(_fmt(t0), style: TextStyle(color: c.text, fontSize: 26, fontWeight: FontWeight.w300)),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text('$cycles ${t('cycles')}', style: TextStyle(color: good ? _green : c.muted, fontSize: 13, fontWeight: FontWeight.w600)),
                  Text('${formatNumber(cycles * 1.5, maxDecimals: 1)} ${t('hours')}', style: TextStyle(color: c.muted, fontSize: 12)),
                ],
              ),
            ],
          ),
        ),
      );
    }
    return FormScaffold(
      title: t('c_sleep'),
      kb: kb,
      order: const <NumController>[],
      children: <Widget>[
        ChipsRow(labels: const <String>['sleep_wake', 'sleep_bed'], selected: _mode, onChanged: (int i) => setState(() => _mode = i)),
        Tap(
          onTap: _pick,
          child: AppCard(
            borderColor: c.accent,
            child: Row(
              children: <Widget>[
                Expanded(child: Text(_fmt(base), style: TextStyle(color: c.text, fontSize: 34, fontWeight: FontWeight.w300))),
                Icon(Icons.access_time_rounded, color: c.accentText),
              ],
            ),
          ),
        ),
        SectionTitle(_mode == 0 ? t('sleep_at') : t('wake_at'), sub: t('sleep_note')),
        ...rows,
      ],
    );
  }
}
