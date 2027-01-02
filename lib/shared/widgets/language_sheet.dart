import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/state/locale_provider.dart';
import '../../l10n/app_l10n.dart';
import 'tr_text.dart';

/// Nama bahasa yang sedang dipakai, untuk ditampilkan di Pengaturan.
String currentLanguageLabel(BuildContext context) {
  final p = context.watch<LocaleProvider>();
  final active = AppL10n.of(context).language.nativeName;
  return p.locale == null ? '${context.tr('System default')} ($active)' : active;
}

/// Bottom sheet pemilih bahasa.
Future<void> showLanguageSheet(BuildContext context) {
  final provider = context.read<LocaleProvider>();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) {
      final selected = provider.locale?.languageCode;
      final cs = Theme.of(ctx).colorScheme;
      return SafeArea(
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Language', style: Theme.of(ctx).textTheme.titleLarge),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.phone_android),
              title: const Text('System default'),
              trailing: selected == null ? Icon(Icons.check, color: cs.primary) : null,
              onTap: () {
                provider.setLocale(null);
                Navigator.pop(ctx);
              },
            ),
            for (final lang in AppL10n.languages)
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(lang.nativeName),
                trailing: selected == lang.code ? Icon(Icons.check, color: cs.primary) : null,
                onTap: () {
                  provider.setLocale(Locale(lang.code));
                  Navigator.pop(ctx);
                },
              ),
            const SizedBox(height: 8),
          ]),
        ),
      );
    },
  );
}
