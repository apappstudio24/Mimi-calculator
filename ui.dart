import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/settings.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import 'ad_banner.dart';
import 'keyboard.dart';

/// Anything that can be pressed, with a small press effect and optional
/// vibration. Works without a Material ancestor.
class Tap extends StatefulWidget {
  const Tap({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.vibrate = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool vibrate;

  @override
  State<Tap> createState() => _TapState();
}

class _TapState extends State<Tap> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => _set(true),
      onTapUp: (_) => _set(false),
      onTapCancel: () => _set(false),
      onTap: widget.onTap == null
          ? null
          : () {
              if (widget.vibrate) haptic();
              widget.onTap!();
            },
      onLongPress: widget.onLongPress == null
          ? null
          : () {
              if (widget.vibrate) haptic();
              widget.onLongPress!();
            },
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 90),
        opacity: _down ? 0.6 : 1,
        child: widget.child,
      ),
    );
  }
}

/// One of the orange line icons from assets/icons.
class MimiIcon extends StatelessWidget {
  const MimiIcon(this.name, {super.key, this.size = 28, this.color});

  final String name;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color tint = color ?? context.mc.accentText;
    return SvgPicture.asset(
      'assets/icons/ic_$name.svg',
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
    );
  }
}

/// A rounded card.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.only(bottom: 12),
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.card,
        borderRadius: BorderRadius.circular(20),
        border: borderColor == null ? null : Border.all(color: borderColor!, width: 1.5),
      ),
      child: child,
    );
  }
}

/// Small grey heading above a block of content.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.sub});

  final String text;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(text, style: TextStyle(color: c.text, fontSize: 15, fontWeight: FontWeight.w600)),
          if (sub != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(sub!, style: TextStyle(color: c.muted, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

/// The big colored card that shows the main answer of a page.
class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.label, required this.value, this.sub, this.color});

  final String label;
  final String value;
  final String? sub;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final Color base = color ?? c.accent;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color.alphaBlend(base.withAlpha(c.isDark ? 70 : 170), c.card),
            Color.alphaBlend(base.withAlpha(c.isDark ? 150 : 235), c.card),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: TextStyle(color: c.isDark ? Colors.white70 : Colors.white, fontSize: 13)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w300),
            ),
          ),
          if (sub != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(sub!, style: TextStyle(color: c.isDark ? Colors.white70 : Colors.white, fontSize: 12)),
            ),
        ],
      ),
    );
  }
}

/// A line like "Principal ........ 5,00,000" with an optional color dot.
class SummaryRow extends StatelessWidget {
  const SummaryRow({super.key, required this.label, required this.value, this.dot, this.bold = false});

  final String label;
  final String value;
  final Color? dot;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          if (dot != null)
            Container(
              width: 10,
              height: 10,
              margin: const EdgeInsetsDirectional.only(end: 10),
              decoration: BoxDecoration(color: dot, borderRadius: BorderRadius.circular(3)),
            ),
          Expanded(
            child: Text(label, style: TextStyle(color: bold ? c.text : c.muted, fontSize: 14)),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(color: c.text, fontSize: 15, fontWeight: bold ? FontWeight.w700 : FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Thin line between rows.
class Hairline extends StatelessWidget {
  const Hairline({super.key});

  @override
  Widget build(BuildContext context) => Container(height: 1, color: context.mc.line);
}

/// A row of small choices, one of which is selected.
class ChipsRow extends StatelessWidget {
  const ChipsRow({
    super.key,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.translate = true,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;
  final bool translate;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: <Widget>[
          for (int i = 0; i < labels.length; i++)
            Tap(
              onTap: () => onChanged(i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: i == selected ? c.accent : c.card,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  translate ? t(labels[i]) : labels[i],
                  style: TextStyle(
                    color: i == selected ? c.onAccent : c.muted,
                    fontSize: 13,
                    fontWeight: i == selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// On/off switch in the app style.
class MimiSwitch extends StatelessWidget {
  const MimiSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    return Tap(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 44,
        height: 26,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: value ? c.accent : (c.isDark ? const Color(0x40FFFFFF) : const Color(0x33000000)),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 20,
          height: 20,
          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

/// Top bar of every converter page: back arrow and a small, light title.
class PageHeader extends StatelessWidget {
  const PageHeader({super.key, required this.title, this.actions = const <Widget>[]});

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 8, 2),
      child: Row(
        children: <Widget>[
          Tap(
            onTap: () => Navigator.of(context).maybePop(),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: c.text),
            ),
          ),
          Expanded(
            child: Text(title, style: TextStyle(color: c.muted, fontSize: 16, fontWeight: FontWeight.w500)),
          ),
          ...actions,
        ],
      ),
    );
  }
}

/// Shows a list in a bottom sheet and returns the chosen index.
Future<int?> pickFromList(
  BuildContext context, {
  required String title,
  required List<String> items,
  List<String>? subtitles,
  int? selected,
}) {
  return showModalBottomSheet<int>(
    context: context,
    backgroundColor: context.mc.isDark ? const Color(0xFF141416) : Colors.white,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (BuildContext sheetContext) {
      final MimiColors c = sheetContext.mc;
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.75),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(title, style: TextStyle(color: c.text, fontSize: 17, fontWeight: FontWeight.w600)),
                ),
              ),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (BuildContext _, int i) {
                    final bool on = i == selected;
                    return Tap(
                      onTap: () => Navigator.of(sheetContext).pop(i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                        color: on ? c.accent.withAlpha(36) : Colors.transparent,
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(items[i], style: TextStyle(color: c.text, fontSize: 15, fontWeight: on ? FontWeight.w600 : FontWeight.w400)),
                                  if (subtitles != null)
                                    Text(subtitles[i], style: TextStyle(color: c.muted, fontSize: 12)),
                                ],
                              ),
                            ),
                            if (on) Icon(Icons.check_rounded, color: c.accentText, size: 20),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// A confirm dialog with explicit colors (no system theme needed).
Future<bool> confirmDialog(BuildContext context, {required String message, required String yes}) async {
  final bool? ok = await showDialog<bool>(
    context: context,
    builder: (BuildContext d) {
      final MimiColors c = d.mc;
      return Dialog(
        backgroundColor: c.isDark ? const Color(0xFF1C1C1F) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(message, style: TextStyle(color: c.text, fontSize: 16)),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  Tap(
                    onTap: () => Navigator.of(d).pop(false),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(t('cancel'), style: TextStyle(color: c.muted, fontSize: 15)),
                    ),
                  ),
                  Tap(
                    onTap: () => Navigator.of(d).pop(true),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Text(yes, style: const TextStyle(color: Color(0xFFFF5A4D), fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
  return ok ?? false;
}

/// Small message at the bottom of the screen.
void showToast(BuildContext context, String message) {
  final ScaffoldMessengerState? m = ScaffoldMessenger.maybeOf(context);
  if (m == null) return;
  m.hideCurrentSnackBar();
  m.showSnackBar(
    SnackBar(
      content: Text(message, style: const TextStyle(color: Colors.white)),
      backgroundColor: const Color(0xFF2B2B30),
      behavior: SnackBarBehavior.floating,
      duration: const Duration(milliseconds: 1400),
    ),
  );
}

/// The frame of every converter page: header, scrolling content, and at the
/// bottom either the ad banner or the app keyboard.
class FormScaffold extends StatelessWidget {
  const FormScaffold({
    super.key,
    required this.title,
    required this.kb,
    required this.order,
    required this.children,
    this.headerActions = const <Widget>[],
  });

  final String title;
  final KeyboardController kb;
  final List<NumController> order;
  final List<Widget> children;
  final List<Widget> headerActions;

  @override
  Widget build(BuildContext context) {
    kb.order = order;
    return ListenableBuilder(
      listenable: kb,
      builder: (BuildContext context, Widget? _) {
        final bool open = kb.active != null;
        return PopScope(
          canPop: !open,
          onPopInvokedWithResult: (bool didPop, Object? result) {
            if (!didPop) kb.close();
          },
          child: Scaffold(
            body: SafeArea(
              child: Column(
                children: <Widget>[
                  PageHeader(title: title, actions: headerActions),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: Directionality(
                        textDirection: Directionality.of(context),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
                      ),
                    ),
                  ),
                  if (open) MimiKeyboard(kb: kb) else const AdBanner(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
