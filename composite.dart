import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'charts.dart';
import 'ui.dart';

/// Round chart on the left and a legend with percentages on the right.
class PieCard extends StatelessWidget {
  const PieCard({super.key, required this.labels, required this.values, required this.colors});

  final List<String> labels;
  final List<double> values;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final double total = values.fold<double>(0, (double a, double b) => a + (b > 0 ? b : 0));
    return AppCard(
      child: Row(
        children: <Widget>[
          PieChart(values: values, colors: colors, size: 104, track: c.line),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              children: <Widget>[
                for (int i = 0; i < labels.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 10,
                          height: 10,
                          margin: const EdgeInsetsDirectional.only(end: 8),
                          decoration: BoxDecoration(color: colors[i % colors.length], borderRadius: BorderRadius.circular(3)),
                        ),
                        Expanded(child: Text(labels[i], style: TextStyle(color: c.muted, fontSize: 13))),
                        Text(
                          total <= 0 ? '0%' : '${formatNumber(values[i] / total * 100, maxDecimals: 1)}%',
                          style: TextStyle(color: c.text, fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Card with a title, a color legend and a stacked bar chart.
class BarsCard extends StatelessWidget {
  const BarsCard({
    super.key,
    required this.title,
    required this.bottomLabel,
    required this.topLabel,
    required this.bottom,
    required this.top,
    required this.labels,
    required this.bottomColor,
    required this.topColor,
  });

  final String title;
  final String bottomLabel;
  final String topLabel;
  final List<double> bottom;
  final List<double> top;
  final List<String> labels;
  final Color bottomColor;
  final Color topColor;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    Widget legend(String text, Color color) => Padding(
          padding: const EdgeInsetsDirectional.only(end: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(width: 10, height: 10, margin: const EdgeInsetsDirectional.only(end: 6), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
              Text(text, style: TextStyle(color: c.muted, fontSize: 12)),
            ],
          ),
        );
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: TextStyle(color: c.text, fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Row(children: <Widget>[legend(bottomLabel, bottomColor), legend(topLabel, topColor)]),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: StackedBars(
              bottom: bottom,
              top: top,
              bottomColor: bottomColor,
              topColor: topColor,
              labels: labels,
              textColor: c.muted,
              gridColor: c.line,
              prefix: settings0Prefix(),
            ),
          ),
        ],
      ),
    );
  }
}

String settings0Prefix() => currencyPrefix.trim();

/// One row of an [ExpandTable].
class TableRowData {
  const TableRowData(this.cells, {this.details = const <List<String>>[]});

  final List<String> cells;
  final List<List<String>> details;
}

/// A table whose rows can be tapped to show more lines under them.
class ExpandTable extends StatefulWidget {
  const ExpandTable({super.key, required this.headers, required this.rows, this.flex = const <int>[2, 3, 3, 3], this.onSelect, this.selected});

  final List<String> headers;
  final List<TableRowData> rows;
  final List<int> flex;
  final ValueChanged<int>? onSelect;
  final int? selected;

  @override
  State<ExpandTable> createState() => _ExpandTableState();
}

class _ExpandTableState extends State<ExpandTable> {
  final Set<int> _open = <int>{};

  Widget _cells(List<String> cells, TextStyle style) {
    return Row(
      children: <Widget>[
        for (int i = 0; i < cells.length; i++)
          Expanded(
            flex: widget.flex[i],
            child: Text(
              cells[i],
              textAlign: i == 0 ? TextAlign.start : TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: style,
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final TextStyle head = TextStyle(color: c.muted, fontSize: 11);
    final TextStyle body = TextStyle(color: c.text, fontSize: 12, fontWeight: FontWeight.w500);
    final TextStyle sub = TextStyle(color: c.muted, fontSize: 11);
    return Column(
      children: <Widget>[
        Padding(padding: const EdgeInsets.fromLTRB(4, 0, 4, 8), child: _cells(widget.headers, head)),
        for (int r = 0; r < widget.rows.length; r++) ...<Widget>[
          Tap(
            vibrate: false,
            onTap: widget.onSelect != null
                ? () => widget.onSelect!(r)
                : (widget.rows[r].details.isEmpty
                    ? null
                    : () => setState(() {
                          if (!_open.add(r)) _open.remove(r);
                        })),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 11),
              decoration: BoxDecoration(
                color: widget.selected == r ? c.accent.withAlpha(60) : (r.isOdd ? c.keyBg.withAlpha(c.isDark ? 120 : 160) : Colors.transparent),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: <Widget>[
                  if (widget.rows[r].details.isNotEmpty)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 2),
                      child: Icon(_open.contains(r) ? Icons.keyboard_arrow_down_rounded : Icons.keyboard_arrow_right_rounded, size: 16, color: c.accentText),
                    ),
                  Expanded(child: _cells(widget.rows[r].cells, body)),
                ],
              ),
            ),
          ),
          if (_open.contains(r))
            for (final List<String> d in widget.rows[r].details)
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 4, 4, 4),
                child: d.length == widget.headers.length
                    ? _cells(d, sub)
                    : Row(
                        children: <Widget>[
                          Expanded(child: Text(d[0], style: sub)),
                          Text(d.length > 1 ? d[1] : '', style: body),
                        ],
                      ),
              ),
        ],
      ],
    );
  }
}

/// Shown instead of results when something is missing or wrong.
class HintCard extends StatelessWidget {
  const HintCard({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    return AppCard(
      child: Row(
        children: <Widget>[
          Icon(Icons.info_outline_rounded, color: c.accentText, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: c.muted, fontSize: 13))),
        ],
      ),
    );
  }
}

/// Short note under the results ("estimates only").
class Disclaimer extends StatelessWidget {
  const Disclaimer({super.key, this.text});

  final String? text;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(text ?? t('estimates_only'), style: TextStyle(color: c.muted, fontSize: 11.5)),
    );
  }
}
