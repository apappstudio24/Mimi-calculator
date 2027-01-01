import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../widgets/composite.dart';
import '../widgets/keyboard.dart';
import '../widgets/ui.dart';

enum GrowthMode { sip, rd, fd, compound, simple }

class _YearRow {
  _YearRow(this.invested, this.value, this.deposit);

  final double invested;
  final double value;
  final double deposit;
}

/// SIP, RD, FD, compound interest and simple interest, with a year by year
/// table and chart.
class GrowthPage extends StatefulWidget {
  const GrowthPage({super.key, required this.mode});

  final GrowthMode mode;

  @override
  State<GrowthPage> createState() => _GrowthPageState();
}

class _GrowthPageState extends State<GrowthPage> with FormMixin<GrowthPage> {
  late final NumController _amount = numCtl('', decimals: 2);
  late final NumController _rate = numCtl('', decimals: 2);
  late final NumController _years = numCtl('', decimals: 0, maxInt: 2);
  int _freq = 0;

  static const List<int> _freqValues = <int>[1, 2, 4, 12, 365];
  static const List<String> _freqLabels = <String>['f_yearly', 'f_half', 'f_quarterly', 'f_monthly', 'f_daily'];

  GrowthMode get mode => widget.mode;
  bool get _monthly => mode == GrowthMode.sip || mode == GrowthMode.rd;

  String get _title {
    switch (mode) {
      case GrowthMode.sip:
        return t('c_sip');
      case GrowthMode.rd:
        return t('c_rd');
      case GrowthMode.fd:
        return t('c_fd');
      case GrowthMode.compound:
        return t('c_compound');
      case GrowthMode.simple:
        return t('c_interest');
    }
  }

  String get _amountLabel => _monthly ? t('monthly_investment') : (mode == GrowthMode.simple ? t('principal') : t('deposit_amount'));

  List<_YearRow> _compute(double amount, double rate, int years) {
    final List<_YearRow> rows = <_YearRow>[];
    double v = 0;
    for (int y = 1; y <= years; y++) {
      switch (mode) {
        case GrowthMode.sip:
          final double i = rate / 1200;
          for (int m = 0; m < 12; m++) {
            v = (v + amount) * (1 + i);
          }
          rows.add(_YearRow(amount * 12 * y, v, amount * 12));
        case GrowthMode.rd:
          final double q = rate / 400;
          final double g = math.pow(1 + q, 1 / 3).toDouble();
          for (int m = 0; m < 12; m++) {
            v = (v + amount) * g;
          }
          rows.add(_YearRow(amount * 12 * y, v, amount * 12));
        case GrowthMode.fd:
          rows.add(_YearRow(amount, amount * math.pow(1 + rate / 400, 4 * y).toDouble(), 0));
        case GrowthMode.compound:
          final int f = _freqValues[_freq];
          rows.add(_YearRow(amount, amount * math.pow(1 + rate / (100 * f), f * y).toDouble(), 0));
        case GrowthMode.simple:
          rows.add(_YearRow(amount, amount + amount * rate * y / 100, 0));
      }
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    const Color teal = Color(0xFF19D3C5);
    final List<Widget> out = <Widget>[
      NumField(controller: _amount, kb: kb, label: _amountLabel, prefix: currencyBoxPrefix),
      NumField(controller: _rate, kb: kb, label: mode == GrowthMode.sip ? t('expected_return') : t('interest_rate_pa'), suffix: '%'),
      NumField(controller: _years, kb: kb, label: t('time_period'), suffix: t('years')),
    ];
    if (mode == GrowthMode.compound) {
      out.add(Padding(padding: const EdgeInsets.only(bottom: 6), child: Text(t('compounding'), style: TextStyle(color: c.muted, fontSize: 12))));
      out.add(ChipsRow(labels: _freqLabels, selected: _freq, onChanged: (int i) => setState(() => _freq = i)));
    }
    if (submitted) {
      final double? amount = _amount.value;
      final double? rate = _rate.value;
      final double? yrs = _years.value;
      if (amount == null || rate == null || yrs == null || amount <= 0 || rate < 0 || rate > 100 || yrs < 1 || yrs > 60) {
        out.add(HintCard(text: t('check_values')));
      } else {
        final int years = yrs.round();
        final List<_YearRow> rows = _compute(amount, rate, years);
        final _YearRow last = rows.last;
        final double returns = last.value - last.invested;
        final bool simple = mode == GrowthMode.simple;
        out.addAll(<Widget>[
          HeroCard(label: simple ? t('total_amount') : t('maturity_value'), value: fmtMoney(last.value)),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: <Widget>[
                SummaryRow(label: simple ? t('principal') : t('invested_amount'), value: fmtMoney(last.invested), dot: teal),
                const Hairline(),
                SummaryRow(label: simple ? t('total_interest') : t('estimated_returns'), value: fmtMoney(returns), dot: c.accent),
                const Hairline(),
                SummaryRow(label: simple ? t('total_amount') : t('total_value'), value: fmtMoney(last.value), bold: true),
              ],
            ),
          ),
          PieCard(
            labels: <String>[simple ? t('principal') : t('invested'), simple ? t('interest') : t('returns')],
            values: <double>[last.invested, returns],
            colors: <Color>[teal, c.accent],
          ),
          BarsCard(
            title: t('growth_each_year'),
            bottomLabel: simple ? t('principal') : t('invested'),
            topLabel: simple ? t('interest') : t('returns'),
            bottom: <double>[for (final _YearRow r in rows) r.invested],
            top: <double>[for (final _YearRow r in rows) r.value - r.invested],
            labels: <String>[for (int i = 1; i <= years; i++) '$i'],
            bottomColor: teal,
            topColor: c.accent,
          ),
          AppCard(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(padding: const EdgeInsets.only(left: 4), child: SectionTitle(t('year_wise'), sub: t('tap_year'))),
                ExpandTable(
                  headers: <String>[t('year'), simple ? t('principal') : t('invested'), simple ? t('interest') : t('returns'), simple ? t('total_amount') : t('value')],
                  rows: <TableRowData>[
                    for (int y = 0; y < years; y++)
                      TableRowData(
                        <String>[
                          '${t('yr')} ${y + 1}',
                          fmtMoney(rows[y].invested),
                          fmtMoney(rows[y].value - rows[y].invested),
                          fmtMoney(rows[y].value),
                        ],
                        details: <List<String>>[
                          if (_monthly) <String>[t('deposited_this_year'), fmtMoney(rows[y].deposit)],
                          <String>[
                            t('earned_this_year'),
                            fmtMoney((rows[y].value - rows[y].invested) - (y == 0 ? 0 : rows[y - 1].value - rows[y - 1].invested)),
                          ],
                        ],
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Disclaimer(),
        ]);
      }
    }
    return FormScaffold(title: _title, kb: kb, order: <NumController>[_amount, _rate, _years], children: out);
  }
}
