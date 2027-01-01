import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../widgets/ad_banner.dart';
import '../widgets/ui.dart';
import 'history_store.dart';

/// The list of earlier calculations. Tap one to use its result again,
/// press and hold to copy or delete it.
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  String _dayLabel(DateTime d) {
    final DateTime now = DateTime.now();
    if (d.year == now.year && d.month == now.month && d.day == now.day) return t('today');
    final DateTime y = now.subtract(const Duration(days: 1));
    if (d.year == y.year && d.month == y.month && d.day == y.day) return t('yesterday');
    const List<String> m = <String>['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${d.day} ${m[d.month - 1]} ${d.year}';
  }

  Future<void> _options(BuildContext context, HistoryEntry e) async {
    final MimiColors c = context.mc;
    final String? action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: c.isDark ? const Color(0xFF1C1C1F) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (BuildContext sheet) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SizedBox(height: 8),
              _SheetRow(icon: Icons.copy_rounded, label: t('copy'), color: c.text, onTap: () => Navigator.of(sheet).pop('copy')),
              _SheetRow(icon: Icons.delete_outline_rounded, label: t('delete'), color: const Color(0xFFFF5A4D), onTap: () => Navigator.of(sheet).pop('delete')),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: e.result.replaceAll(',', '')));
      if (context.mounted) showToast(context, t('copied'));
    } else if (action == 'delete') {
      historyStore.remove(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            PageHeader(
              title: t('history'),
              actions: <Widget>[
                ListenableBuilder(
                  listenable: historyStore,
                  builder: (BuildContext context, Widget? _) {
                    if (historyStore.items.isEmpty) return const SizedBox.shrink();
                    return Tap(
                      onTap: () async {
                        final bool ok = await confirmDialog(context, message: t('confirm_clear'), yes: t('delete'));
                        if (ok) historyStore.clear();
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Text(t('clear_all'), style: TextStyle(color: c.accentText, fontSize: 14, fontWeight: FontWeight.w600)),
                      ),
                    );
                  },
                ),
              ],
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: historyStore,
                builder: (BuildContext context, Widget? _) {
                  final List<HistoryEntry> items = historyStore.items;
                  if (items.isEmpty) {
                    return Center(child: Text(t('no_history'), style: TextStyle(color: c.muted, fontSize: 15)));
                  }
                  final List<Widget> rows = <Widget>[];
                  String lastDay = '';
                  for (final HistoryEntry e in items) {
                    final String day = _dayLabel(e.time);
                    if (day != lastDay) {
                      lastDay = day;
                      rows.add(Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
                        child: Text(day, style: TextStyle(color: c.muted, fontSize: 12)),
                      ));
                    }
                    rows.add(Tap(
                      onTap: () => Navigator.of(context).pop(e.result.replaceAll(',', '')),
                      onLongPress: () => _options(context, e),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(e.expression, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: c.muted, fontSize: 13)),
                              const SizedBox(height: 2),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(e.result, style: TextStyle(color: c.text, fontSize: 24, fontWeight: FontWeight.w300)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ));
                  }
                  return ListView(padding: const EdgeInsets.only(bottom: 12), children: rows);
                },
              ),
            ),
            const AdBanner(),
          ],
        ),
      ),
    );
  }
}

class _SheetRow extends StatelessWidget {
  const _SheetRow({required this.icon, required this.label, required this.color, required this.onTap});

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tap(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: <Widget>[
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 16),
            Text(label, style: TextStyle(color: color, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
