import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../widgets/composite.dart';
import '../widgets/keyboard.dart';
import '../widgets/ui.dart';

const List<String> _months = <String>['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
const List<String> _days = <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String dateText(DateTime d) => '${_days[d.weekday - 1]}, ${d.day} ${_months[d.month - 1]} ${d.year}';

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

class _Ymd {
  const _Ymd(this.years, this.months, this.days);

  final int years;
  final int months;
  final int days;
}

/// Years, months and days from [a] to [b] ([a] is the earlier date).
_Ymd _ymd(DateTime a, DateTime b) {
  int y = b.year - a.year;
  int m = b.month - a.month;
  int d = b.day - a.day;
  if (d < 0) {
    m -= 1;
    d += DateTime(b.year, b.month, 0).day;
  }
  if (m < 0) {
    y -= 1;
    m += 12;
  }
  return _Ymd(y, m, d);
}

int _daysBetween(DateTime a, DateTime b) {
  return DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;
}

/// A box that shows a date and opens the calendar when touched.
class _DateBox extends StatelessWidget {
  const _DateBox({required this.label, required this.value, required this.onPick});

  final String label;
  final DateTime? value;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    return Tap(
      onTap: onPick,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(18)),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(label, style: TextStyle(color: c.muted, fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(
                    value == null ? t('select_date') : dateText(value!),
                    style: TextStyle(color: value == null ? c.muted : c.text, fontSize: 20, fontWeight: FontWeight.w300),
                  ),
                ],
              ),
            ),
            Icon(Icons.calendar_month_rounded, color: c.accentText),
          ],
        ),
      ),
    );
  }
}

Future<DateTime?> _pickDate(BuildContext context, DateTime? initial, {DateTime? first, DateTime? last}) {
  return showDatePicker(
    context: context,
    initialDate: initial ?? DateTime.now(),
    firstDate: first ?? DateTime(1900),
    lastDate: last ?? DateTime(2200),
    initialEntryMode: DatePickerEntryMode.calendarOnly,
  );
}

Widget _statRows(List<List<String>> rows) {
  return AppCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Column(
      children: <Widget>[
        for (int i = 0; i < rows.length; i++) ...<Widget>[
          if (i > 0) const Hairline(),
          SummaryRow(label: rows[i][0], value: rows[i][1]),
        ],
      ],
    ),
  );
}

String _ymdText(_Ymd v) => '${v.years} ${t('years')} ${v.months} ${t('months')} ${v.days} ${t('days')}';

// -------------------------------------------------------------------- age

class AgePage extends StatefulWidget {
  const AgePage({super.key});

  @override
  State<AgePage> createState() => _AgePageState();
}

class _AgePageState extends State<AgePage> with FormMixin<AgePage> {
  DateTime? _birth;
  DateTime _on = _dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final List<Widget> out = <Widget>[
      _DateBox(
        label: t('date_of_birth'),
        value: _birth,
        onPick: () async {
          final DateTime? d = await _pickDate(context, _birth ?? DateTime(2000), last: DateTime.now());
          if (d != null) setState(() => _birth = _dateOnly(d));
        },
      ),
      _DateBox(
        label: t('age_on'),
        value: _on,
        onPick: () async {
          final DateTime? d = await _pickDate(context, _on);
          if (d != null) setState(() => _on = _dateOnly(d));
        },
      ),
    ];
    final DateTime? birth = _birth;
    if (birth != null) {
      if (_on.isBefore(birth)) {
        out.add(HintCard(text: t('check_values')));
      } else {
        final _Ymd age = _ymd(birth, _on);
        final int totalDays = _daysBetween(birth, _on);
        // Next birthday (Feb 29 birthdays are celebrated on 1 March in other years).
        DateTime nextBirthday(int year) {
          if (birth.month == 2 && birth.day == 29) {
            final bool leap = (year % 4 == 0 && year % 100 != 0) || year % 400 == 0;
            return leap ? DateTime(year, 2, 29) : DateTime(year, 3, 1);
          }
          return DateTime(year, birth.month, birth.day);
        }

        DateTime next = nextBirthday(_on.year);
        if (next.isBefore(_on)) next = nextBirthday(_on.year + 1);
        final int toNext = _daysBetween(_on, next);
        out.addAll(<Widget>[
          HeroCard(label: t('your_age'), value: '${age.years} ${t('years')}', sub: _ymdText(age)),
          _statRows(<List<String>>[
            <String>[t('total_months'), formatNumber((age.years * 12 + age.months).toDouble(), maxDecimals: 0)],
            <String>[t('total_weeks'), formatNumber((totalDays / 7).floorToDouble(), maxDecimals: 0)],
            <String>[t('total_days'), formatNumber(totalDays.toDouble(), maxDecimals: 0)],
            <String>[t('total_hours'), formatNumber(totalDays * 24.0, maxDecimals: 0)],
            <String>[t('next_birthday'), toNext == 0 ? t('today') : '$toNext ${t('days')}'],
            <String>[t('on_day'), dateText(next)],
          ]),
        ]);
      }
    }
    return FormScaffold(title: t('c_age'), kb: kb, order: const <NumController>[], children: out);
  }
}

// ------------------------------------------------------- date difference

class DateDiffPage extends StatefulWidget {
  const DateDiffPage({super.key});

  @override
  State<DateDiffPage> createState() => _DateDiffPageState();
}

class _DateDiffPageState extends State<DateDiffPage> with FormMixin<DateDiffPage> {
  DateTime _a = _dateOnly(DateTime.now());
  DateTime? _b;

  @override
  Widget build(BuildContext context) {
    final List<Widget> out = <Widget>[
      _DateBox(
        label: t('from_date'),
        value: _a,
        onPick: () async {
          final DateTime? d = await _pickDate(context, _a);
          if (d != null) setState(() => _a = _dateOnly(d));
        },
      ),
      _DateBox(
        label: t('to_date'),
        value: _b,
        onPick: () async {
          final DateTime? d = await _pickDate(context, _b ?? _a.add(const Duration(days: 30)));
          if (d != null) setState(() => _b = _dateOnly(d));
        },
      ),
    ];
    final DateTime? b = _b;
    if (b != null) {
      final bool swap = b.isBefore(_a);
      final DateTime from = swap ? b : _a;
      final DateTime to = swap ? _a : b;
      final _Ymd v = _ymd(from, to);
      final int days = _daysBetween(from, to);
      out.addAll(<Widget>[
        HeroCard(label: t('difference'), value: '${formatNumber(days.toDouble(), maxDecimals: 0)} ${t('days')}', sub: _ymdText(v)),
        _statRows(<List<String>>[
          <String>[t('total_months'), formatNumber((v.years * 12 + v.months).toDouble(), maxDecimals: 0)],
          <String>[t('total_weeks'), '${formatNumber((days ~/ 7).toDouble(), maxDecimals: 0)} + ${days % 7} ${t('days')}'],
          <String>[t('total_hours'), formatNumber(days * 24.0, maxDecimals: 0)],
          <String>[t('total_minutes'), formatNumber(days * 1440.0, maxDecimals: 0)],
        ]),
      ]);
    }
    return FormScaffold(title: t('c_datediff'), kb: kb, order: const <NumController>[], children: out);
  }
}
