import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../widgets/ui.dart';
import 'registry.dart';

/// The grid of converters. No sections, just the icons.
class ConverterMenuPage extends StatelessWidget {
  const ConverterMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    final MimiColors c = context.mc;
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 96,
        mainAxisSpacing: 14,
        crossAxisSpacing: 6,
        mainAxisExtent: 104,
      ),
      itemCount: kConverters.length,
      itemBuilder: (BuildContext context, int i) {
        final ConverterDef d = kConverters[i];
        return Tap(
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: d.builder)),
          child: Column(
            children: <Widget>[
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(color: c.keyBg, borderRadius: BorderRadius.circular(19)),
                alignment: Alignment.center,
                child: MimiIcon(d.icon, size: 34),
              ),
              const SizedBox(height: 7),
              Expanded(
                child: Text(
                  t(d.titleKey),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: c.muted, fontSize: 11, height: 1.15),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
