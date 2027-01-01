import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/links.dart';
import '../core/settings.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../widgets/ad_banner.dart';
import '../widgets/ui.dart';
import 'language_page.dart';

/// Settings in the "frosted glass" style.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  Future<void> _open(BuildContext context, String url) async {
    bool ok = false;
    try {
      ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) showToast(context, t('could_not_open'));
  }

  Future<void> _rate(BuildContext context) async {
    bool ok = false;
    try {
      ok = await launchUrl(Uri.parse('market://details?id=$kPackageId'), mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) {
      await _open(context, 'https://play.google.com/store/apps/details?id=$kPackageId');
    }
  }

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final bool dark = c.isDark;
    return Scaffold(
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: dark ? const <Color>[Color(0xFF0A0A10), Color(0xFF16112A)] : const <Color>[Color(0xFFF4F5FA), Color(0xFFEDEBFA)],
                ),
              ),
            ),
          ),
          Positioned(left: -80, top: 120, child: _Blob(color: c.accent, size: 260, alpha: dark ? 150 : 110)),
          Positioned(right: -90, top: 420, child: _Blob(color: const Color(0xFF7B4DFF), size: 280, alpha: dark ? 130 : 90)),
          Positioned(left: 20, bottom: -70, child: _Blob(color: const Color(0xFF19D3C5), size: 230, alpha: dark ? 90 : 70)),
          SafeArea(
            child: Column(
              children: <Widget>[
                PageHeader(title: t('settings')),
                Expanded(
                  child: ListenableBuilder(
                    listenable: settings,
                    builder: (BuildContext context, Widget? _) {
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        children: <Widget>[
                          _Glass(
                            children: <Widget>[
                              _Row(
                                title: t('theme'),
                                trailing: _Segmented(
                                  labels: <String>[t('light'), t('dark'), t('system')],
                                  selected: settings.themeMode == ThemeMode.light ? 0 : (settings.themeMode == ThemeMode.dark ? 1 : 2),
                                  onChanged: (int i) => settings.themeMode = <ThemeMode>[ThemeMode.light, ThemeMode.dark, ThemeMode.system][i],
                                ),
                              ),
                              _Row(
                                title: t('number_format'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(t('global'), style: TextStyle(color: settings.indiaFormat ? c.muted : c.accentText, fontSize: 12, fontWeight: FontWeight.w600)),
                                    const SizedBox(width: 8),
                                    MimiSwitch(value: settings.indiaFormat, onChanged: (bool v) => settings.indiaFormat = v),
                                    const SizedBox(width: 8),
                                    Text(t('india'), style: TextStyle(color: settings.indiaFormat ? c.accentText : c.muted, fontSize: 12, fontWeight: FontWeight.w600)),
                                  ],
                                ),
                                subtitle: settings.indiaFormat ? '12,34,567' : '1,234,567',
                              ),
                              _Row(
                                title: t('language'),
                                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (BuildContext _) => const LanguagePage())),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    Text(kLanguages[settings.language] ?? 'English', style: TextStyle(color: c.muted, fontSize: 14)),
                                    Icon(Icons.chevron_right_rounded, color: c.muted, size: 20),
                                  ],
                                ),
                              ),
                              _Row(
                                title: t('vibration'),
                                trailing: MimiSwitch(value: settings.vibration, onChanged: (bool v) {
                                  settings.vibration = v;
                                  haptic();
                                }),
                              ),
                              _Row(
                                title: t('accent_color'),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    for (int i = 0; i < kAccentColors.length; i++)
                                      Tap(
                                        onTap: () => settings.accent = i,
                                        child: Container(
                                          width: 22,
                                          height: 22,
                                          margin: const EdgeInsetsDirectional.only(start: 7),
                                          decoration: BoxDecoration(
                                            color: kAccentColors[i],
                                            shape: BoxShape.circle,
                                            border: settings.accent == i ? Border.all(color: c.text, width: 2) : null,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          _Glass(
                            children: <Widget>[
                              _Row(title: t('privacy_policy'), onTap: () => _open(context, kPrivacyUrl), trailing: Icon(Icons.open_in_new_rounded, color: c.muted, size: 18)),
                              _Row(title: t('data_safety'), onTap: () => _open(context, kDataSafetyUrl), trailing: Icon(Icons.open_in_new_rounded, color: c.muted, size: 18)),
                              _Row(title: t('rate_app'), onTap: () => _rate(context), trailing: Icon(Icons.star_outline_rounded, color: c.muted, size: 20)),
                            ],
                          ),
                          _Glass(
                            children: <Widget>[
                              Padding(
                                padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                                child: Text(t('about'), style: TextStyle(color: c.text, fontSize: 15, fontWeight: FontWeight.w600)),
                              ),
                              _Info(label: t('app'), value: kAppName),
                              _Info(label: t('version'), value: kAppVersion),
                              _Info(label: t('developer'), value: kDeveloper),
                              _Info(label: t('contact'), value: kContactEmail, onTap: () => _open(context, 'mailto:$kContactEmail')),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const AdBanner(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.size, required this.alpha});

  final Color color;
  final double size;
  final int alpha;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
      child: Container(width: size, height: size, decoration: BoxDecoration(color: color.withAlpha(alpha), shape: BoxShape.circle)),
    );
  }
}

class _Glass extends StatelessWidget {
  const _Glass({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final List<Widget> rows = <Widget>[];
    for (int i = 0; i < children.length; i++) {
      if (i > 0) rows.add(Container(height: 1, color: c.isDark ? const Color(0x17FFFFFF) : const Color(0x14000000)));
      rows.add(children[i]);
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
          child: Container(
            decoration: BoxDecoration(
              color: c.isDark ? const Color(0x14FFFFFF) : const Color(0x99FFFFFF),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: c.isDark ? const Color(0x26FFFFFF) : const Color(0xB3FFFFFF)),
            ),
            child: Column(children: rows),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.title, required this.trailing, this.onTap, this.subtitle});

  final String title;
  final Widget trailing;
  final VoidCallback? onTap;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final Widget row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: TextStyle(color: c.text, fontSize: 15)),
                if (subtitle != null) Text(subtitle!, style: TextStyle(color: c.muted, fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
    return onTap == null ? row : Tap(onTap: onTap, child: row);
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.label, required this.value, this.onTap});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    final Widget row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(width: 92, child: Text(label, style: TextStyle(color: c.muted, fontSize: 13))),
          Expanded(child: Text(value, style: TextStyle(color: onTap == null ? c.text : c.accentText, fontSize: 13))),
        ],
      ),
    );
    return onTap == null ? row : Tap(onTap: onTap, child: row);
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.labels, required this.selected, required this.onChanged});

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: c.isDark ? const Color(0x1AFFFFFF) : const Color(0x14000000), borderRadius: BorderRadius.circular(12)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          for (int i = 0; i < labels.length; i++)
            Tap(
              onTap: () => onChanged(i),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: i == selected ? c.accent : Colors.transparent, borderRadius: BorderRadius.circular(9)),
                child: Text(labels[i], style: TextStyle(color: i == selected ? c.onAccent : c.muted, fontSize: 12, fontWeight: i == selected ? FontWeight.w600 : FontWeight.w500)),
              ),
            ),
        ],
      ),
    );
  }
}
