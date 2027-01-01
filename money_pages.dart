import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../widgets/composite.dart';
import '../widgets/keyboard.dart';
import '../widgets/ui.dart';

const Color _teal = Color(0xFF19D3C5);
const Color _amber = Color(0xFFFFB020);

// ------------------------------------------------------ loan eligibility

/// How much loan the monthly income can support (50% of income to EMIs).
class LoanEligibilityPage extends StatefulWidget {
  const LoanEligibilityPage({super.key});

  @override
  State<LoanEligibilityPage> createState() => _LoanEligibilityPageState();
}

class _LoanEligibilityPageState extends State<LoanEligibilityPage> with FormMixin<LoanEligibilityPage> {
  late final NumController _income = numCtl('', decimals: 2);
  late final NumController _existing = numCtl('0', decimals: 2);
  late final NumController _rate = numCtl('', decimals: 2);
  late final NumController _years = numCtl('', decimals: 0, maxInt: 2);

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final List<Widget> out = <Widget>[
      NumField(controller: _income, kb: kb, label: t('monthly_income'), prefix: currencyBoxPrefix),
      NumField(controller: _existing, kb: kb, label: t('existing_emi'), prefix: currencyBoxPrefix),
      NumField(controller: _rate, kb: kb, label: t('interest_rate_pa'), suffix: '%'),
      NumField(controller: _years, kb: kb, label: t('tenure'), suffix: t('years')),
    ];
    if (submitted) {
      final double? income = _income.value;
      final double? existing = _existing.value ?? 0;
      final double? rate = _rate.value;
      final double? yrs = _years.value;
      if (income == null || existing == null || rate == null || yrs == null || income <= 0 || rate < 0 || rate > 100 || yrs < 1 || yrs > 50) {
        out.add(HintCard(text: t('check_values')));
      } else {
        final double maxEmi = income * 0.5 - existing;
        if (maxEmi <= 0) {
          out.add(HintCard(text: t('not_eligible')));
        } else {
          final int n = (yrs * 12).round();
          final double r = rate / 1200;
          final double loan = r == 0 ? maxEmi * n : maxEmi * (math.pow(1 + r, n) - 1) / (r * math.pow(1 + r, n));
          final double left = math.max(0, income - maxEmi - existing);
          out.addAll(<Widget>[
            HeroCard(label: t('eligible_loan'), value: fmtMoney(loan)),
            AppCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: <Widget>[
                  SummaryRow(label: t('max_new_emi'), value: fmtMoney(maxEmi), dot: c.accent),
                  const Hairline(),
                  SummaryRow(label: t('existing_emi'), value: fmtMoney(existing), dot: _teal),
                  const Hairline(),
                  SummaryRow(label: t('left_with_you'), value: fmtMoney(left), dot: _amber),
                ],
              ),
            ),
            PieCard(
              labels: <String>[t('max_new_emi'), t('existing_emi'), t('left_with_you')],
              values: <double>[maxEmi, existing, left],
              colors: <Color>[c.accent, _teal, _amber],
            ),
            Disclaimer(text: t('loan_note')),
          ]);
        }
      }
    }
    return FormScaffold(title: t('c_loan'), kb: kb, order: <NumController>[_income, _existing, _rate, _years], children: out);
  }
}

// -------------------------------------------------------------- percentage

/// Five kinds of percentage questions.
class PercentagePage extends StatefulWidget {
  const PercentagePage({super.key});

  @override
  State<PercentagePage> createState() => _PercentagePageState();
}

class _PercentagePageState extends State<PercentagePage> with FormMixin<PercentagePage> {
  late final NumController _a = numCtl('', decimals: 6, negative: true);
  late final NumController _b = numCtl('', decimals: 6, negative: true);
  int _mode = 0;

  static const List<String> _modes = <String>['pct_m1', 'pct_m2', 'pct_m3', 'pct_m4', 'pct_m5'];

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    String labelA;
    String labelB;
    String? sufA;
    String? sufB;
    switch (_mode) {
      case 0:
        labelA = t('percentage');
        sufA = '%';
        labelB = t('of_value');
      case 1:
        labelA = t('value');
        labelB = t('total');
      case 2:
        labelA = t('from_value');
        labelB = t('to_value');
      default:
        labelA = t('percentage');
        sufA = '%';
        labelB = t('amount');
    }
    final List<Widget> out = <Widget>[
      ChipsRow(labels: _modes, selected: _mode, onChanged: (int i) => setState(() => _mode = i)),
      NumField(controller: _a, kb: kb, label: labelA, suffix: sufA),
      NumField(controller: _b, kb: kb, label: labelB, suffix: sufB),
    ];
    if (submitted) {
      final double? a = _a.value;
      final double? b = _b.value;
      if (a == null || b == null || (_mode == 1 && b == 0) || (_mode == 2 && a == 0)) {
        out.add(HintCard(text: t('check_values')));
      } else {
        double result;
        String resultText;
        String label;
        List<double>? pie;
        List<String>? pieLabels;
        switch (_mode) {
          case 0:
            result = a / 100 * b;
            resultText = formatNumber(result);
            label = t('result');
            pie = <double>[result.abs(), (b - result).abs()];
            pieLabels = <String>[t('part'), t('rest')];
          case 1:
            result = a / b * 100;
            resultText = '${formatNumber(result, maxDecimals: 4)}%';
            label = t('result');
            pie = <double>[a.abs(), (b - a).abs()];
            pieLabels = <String>[t('part'), t('rest')];
          case 2:
            result = (b - a) / a.abs() * 100;
            resultText = '${result >= 0 ? '+' : ''}${formatNumber(result, maxDecimals: 4)}%';
            label = result >= 0 ? t('increase') : t('decrease');
          case 3:
            result = b + b * a / 100;
            resultText = formatNumber(result);
            label = t('result');
            pie = <double>[b.abs(), (b * a / 100).abs()];
            pieLabels = <String>[t('amount'), t('percentage')];
          default:
            result = b - b * a / 100;
            resultText = formatNumber(result);
            label = t('result');
            pie = <double>[result.abs(), (b * a / 100).abs()];
            pieLabels = <String>[t('amount'), t('percentage')];
        }
        out.add(HeroCard(label: label, value: resultText));
        if (pie != null && pieLabels != null) {
          out.add(PieCard(labels: pieLabels, values: pie, colors: <Color>[c.accent, _teal]));
        }
      }
    }
    return FormScaffold(title: t('c_percentage'), kb: kb, order: <NumController>[_a, _b], children: out);
  }
}

// ---------------------------------------------------------------- bill split

class BillSplitPage extends StatefulWidget {
  const BillSplitPage({super.key});

  @override
  State<BillSplitPage> createState() => _BillSplitPageState();
}

class _BillSplitPageState extends State<BillSplitPage> with FormMixin<BillSplitPage> {
  late final NumController _bill = numCtl('', decimals: 2);
  late final NumController _tip = numCtl('10', decimals: 2);
  late final NumController _people = numCtl('2', decimals: 0, maxInt: 3);

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final List<Widget> out = <Widget>[
      NumField(controller: _bill, kb: kb, label: t('bill_amount'), prefix: currencyBoxPrefix),
      NumField(controller: _tip, kb: kb, label: t('tip'), suffix: '%'),
      NumField(controller: _people, kb: kb, label: t('people')),
    ];
    if (submitted) {
      final double? bill = _bill.value;
      final double? tip = _tip.value ?? 0;
      final double? people = _people.value;
      if (bill == null || tip == null || people == null || bill <= 0 || tip < 0 || people < 1) {
        out.add(HintCard(text: t('check_values')));
      } else {
        final double tipAmount = bill * tip / 100;
        final double total = bill + tipAmount;
        final int p = people.round();
        out.addAll(<Widget>[
          HeroCard(label: t('each_person_pays'), value: fmtMoney(total / p, decimals: 2)),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: <Widget>[
                SummaryRow(label: t('bill_amount'), value: fmtMoney(bill, decimals: 2), dot: c.accent),
                const Hairline(),
                SummaryRow(label: t('tip_amount'), value: fmtMoney(tipAmount, decimals: 2), dot: _teal),
                const Hairline(),
                SummaryRow(label: t('total_payment'), value: fmtMoney(total, decimals: 2), bold: true),
              ],
            ),
          ),
          PieCard(labels: <String>[t('bill_amount'), t('tip_amount')], values: <double>[bill, tipAmount], colors: <Color>[c.accent, _teal]),
        ]);
      }
    }
    return FormScaffold(title: t('c_split'), kb: kb, order: <NumController>[_bill, _tip, _people], children: out);
  }
}

// ----------------------------------------------------------------- discount

class DiscountPage extends StatefulWidget {
  const DiscountPage({super.key});

  @override
  State<DiscountPage> createState() => _DiscountPageState();
}

class _DiscountPageState extends State<DiscountPage> with FormMixin<DiscountPage> {
  late final NumController _price = numCtl('', decimals: 2);
  late final NumController _d1 = numCtl('', decimals: 2);
  late final NumController _d2 = numCtl('', decimals: 2);

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final List<Widget> out = <Widget>[
      NumField(controller: _price, kb: kb, label: t('original_price'), prefix: currencyBoxPrefix),
      NumField(controller: _d1, kb: kb, label: t('discount'), suffix: '%'),
      NumField(controller: _d2, kb: kb, label: t('extra_discount'), suffix: '%'),
    ];
    if (submitted) {
      final double? price = _price.value;
      final double? d1 = _d1.value ?? 0;
      final double? d2 = _d2.value ?? 0;
      if (price == null || d1 == null || d2 == null || price <= 0 || d1 < 0 || d1 > 100 || d2 < 0 || d2 > 100) {
        out.add(HintCard(text: t('check_values')));
      } else {
        final double finalPrice = price * (1 - d1 / 100) * (1 - d2 / 100);
        final double saved = price - finalPrice;
        out.addAll(<Widget>[
          HeroCard(label: t('you_pay'), value: fmtMoney(finalPrice, decimals: 2)),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: <Widget>[
                SummaryRow(label: t('original_price'), value: fmtMoney(price, decimals: 2)),
                const Hairline(),
                SummaryRow(label: t('you_save'), value: fmtMoney(saved, decimals: 2), dot: _teal),
                const Hairline(),
                SummaryRow(label: t('you_pay'), value: fmtMoney(finalPrice, decimals: 2), dot: c.accent, bold: true),
              ],
            ),
          ),
          PieCard(labels: <String>[t('you_pay'), t('you_save')], values: <double>[finalPrice, saved], colors: <Color>[c.accent, _teal]),
        ]);
      }
    }
    return FormScaffold(title: t('c_discount'), kb: kb, order: <NumController>[_price, _d1, _d2], children: out);
  }
}

// ---------------------------------------------------------------------- GST

class GstPage extends StatefulWidget {
  const GstPage({super.key});

  @override
  State<GstPage> createState() => _GstPageState();
}

class _GstPageState extends State<GstPage> with FormMixin<GstPage> {
  late final NumController _amount = numCtl('', decimals: 2);
  late final NumController _rate = numCtl('18', decimals: 2);
  int _mode = 0; // 0 = add GST, 1 = remove GST

  static const List<String> _quick = <String>['3', '5', '18', '40'];

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final List<Widget> out = <Widget>[
      ChipsRow(labels: const <String>['add_gst', 'remove_gst'], selected: _mode, onChanged: (int i) => setState(() => _mode = i)),
      NumField(controller: _amount, kb: kb, label: _mode == 0 ? t('amount_without_gst') : t('amount_with_gst'), prefix: currencyBoxPrefix),
      NumField(controller: _rate, kb: kb, label: t('gst_rate'), suffix: '%'),
      ListenableBuilder(
        listenable: _rate,
        builder: (BuildContext context, Widget? _) {
          final int sel = _quick.indexOf(_rate.text);
          return ChipsRow(
            labels: <String>[for (final String q in _quick) '$q%'],
            selected: sel,
            translate: false,
            onChanged: (int i) {
              _rate.setText(_quick[i]);
              if (submitted) setState(() {});
            },
          );
        },
      ),
    ];
    if (submitted) {
      final double? amount = _amount.value;
      final double? rate = _rate.value;
      if (amount == null || rate == null || amount <= 0 || rate < 0 || rate > 100) {
        out.add(HintCard(text: t('check_values')));
      } else {
        final double base = _mode == 0 ? amount : amount / (1 + rate / 100);
        final double gst = base * rate / 100;
        final double total = base + gst;
        out.addAll(<Widget>[
          HeroCard(label: _mode == 0 ? t('total_with_gst') : t('amount_without_gst'), value: fmtMoney(_mode == 0 ? total : base, decimals: 2)),
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Column(
              children: <Widget>[
                SummaryRow(label: t('amount_without_gst'), value: fmtMoney(base, decimals: 2), dot: c.accent),
                const Hairline(),
                SummaryRow(label: t('cgst'), value: fmtMoney(gst / 2, decimals: 2), dot: _teal),
                const Hairline(),
                SummaryRow(label: t('sgst'), value: fmtMoney(gst / 2, decimals: 2), dot: _teal),
                const Hairline(),
                SummaryRow(label: t('total_with_gst'), value: fmtMoney(total, decimals: 2), bold: true),
              ],
            ),
          ),
          PieCard(labels: <String>[t('amount_without_gst'), t('gst')], values: <double>[base, gst], colors: <Color>[c.accent, _teal]),
        ]);
      }
    }
    return FormScaffold(title: t('c_gst'), kb: kb, order: <NumController>[_amount, _rate], children: out);
  }
}
