import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../widgets/composite.dart';
import '../widgets/keyboard.dart';
import '../widgets/ui.dart';

class _Month {
  _Month(this.number, this.principal, this.interest, this.balance);

  final int number;
  final double principal;
  final double interest;
  final double balance;
}

class _EmiResult {
  _EmiResult(this.emi, this.total, this.interest, this.principals, this.interests, this.balances, this.months);

  final double emi;
  final double total;
  final double interest;
  final List<double> principals;
  final List<double> interests;
  final List<double> balances;
  final List<List<_Month>> months;
}

_EmiResult _calculate(double loan, double ratePercent, int n) {
  final double r = ratePercent / 1200;
  final double emi = r == 0
      ? loan / n
      : loan * r * math.pow(1 + r, n) / (math.pow(1 + r, n) - 1);
  final List<double> principals = <double>[];
  final List<double> interests = <double>[];
  final List<double> balances = <double>[];
  final List<List<_Month>> months = <List<_Month>>[];
  double balance = loan;
  for (int m = 1; m <= n; m++) {
    final double interest = balance * r;
    double principal = emi - interest;
    if (m == n) principal = balance;
    balance = balance - principal;
    if (balance < 0.005) balance = 0;
    final int y = (m - 1) ~/ 12;
    if (y >= principals.length) {
      principals.add(0);
      interests.add(0);
      balances.add(0);
      months.add(<_Month>[]);
    }
    principals[y] += principal;
    interests[y] += interest;
    balances[y] = balance;
    months[y].add(_Month(m, principal, interest, balance));
  }
  return _EmiResult(emi, emi * n, emi * n - loan, principals, interests, balances, months);
}

/// Loan EMI calculator with yearly and monthly breakdown.
class EmiPage extends StatefulWidget {
  const EmiPage({super.key});

  @override
  State<EmiPage> createState() => _EmiPageState();
}

class _EmiPageState extends State<EmiPage> with FormMixin<EmiPage> {
  late final NumController _loan = numCtl('', decimals: 2);
  late final NumController _rate = numCtl('', decimals: 2);
  late final NumController _tenure = numCtl('', decimals: 0, maxInt: 4);
  int _unit = 0; // 0 = years, 1 = months

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final List<Widget> out = <Widget>[
      NumField(controller: _loan, kb: kb, label: t('loan_amount'), prefix: currencyBoxPrefix),
      NumField(controller: _rate, kb: kb, label: t('interest_rate_pa'), suffix: '%'),
      NumField(controller: _tenure, kb: kb, label: t('tenure'), suffix: t(_unit == 0 ? 'years' : 'months')),
      ChipsRow(labels: const <String>['years', 'months'], selected: _unit, onChanged: (int i) => setState(() => _unit = i)),
    ];
    if (submitted) {
      final double? loan = _loan.value;
      final double? rate = _rate.value;
      final double? ten = _tenure.value;
      final int n = ten == null ? 0 : (_unit == 0 ? (ten * 12).round() : ten.round());
      if (loan == null || rate == null || ten == null || loan <= 0 || n < 1 || n > 600 || rate < 0 || rate > 100) {
        out.add(HintCard(text: t('check_values')));
      } else {
        final _EmiResult r = _calculate(loan, rate, n);
        final int years = r.principals.length;
        out.addAll(<Widget>[
          HeroCard(label: t('monthly_emi'), value: fmtMoney(r.emi)),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: <Widget>[
                SummaryRow(label: t('principal'), value: fmtMoney(loan), dot: c.accent),
                const Hairline(),
                SummaryRow(label: t('total_interest'), value: fmtMoney(r.interest), dot: const Color(0xFF19D3C5)),
                const Hairline(),
                SummaryRow(label: t('total_payment'), value: fmtMoney(r.total), bold: true),
              ],
            ),
          ),
          PieCard(
            labels: <String>[t('principal'), t('total_interest')],
            values: <double>[loan, r.interest],
            colors: <Color>[c.accent, const Color(0xFF19D3C5)],
          ),
          BarsCard(
            title: t('paid_each_year'),
            bottomLabel: t('principal'),
            topLabel: t('interest'),
            bottom: r.principals,
            top: r.interests,
            labels: <String>[for (int i = 1; i <= years; i++) '${t('yr')} $i'],
            bottomColor: c.accent,
            topColor: const Color(0xFF19D3C5),
          ),
          AppCard(
            padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(padding: const EdgeInsets.only(left: 4), child: SectionTitle(t('repayment_schedule'), sub: t('tap_year'))),
                ExpandTable(
                  headers: <String>[t('year'), t('principal'), t('interest'), t('balance')],
                  rows: <TableRowData>[
                    for (int y = 0; y < years; y++)
                      TableRowData(
                        <String>['${t('yr')} ${y + 1}', fmtMoney(r.principals[y]), fmtMoney(r.interests[y]), fmtMoney(r.balances[y])],
                        details: <List<String>>[
                          for (final _Month m in r.months[y])
                            <String>['${t('mo')} ${m.number}', fmtMoney(m.principal), fmtMoney(m.interest), fmtMoney(m.balance)],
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
    return FormScaffold(title: t('c_emi'), kb: kb, order: <NumController>[_loan, _rate, _tenure], children: out);
  }
}
