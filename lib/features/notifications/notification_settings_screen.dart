import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/state/notification_prefs.dart';
import '../../shared/widgets/tr_text.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<NotificationPrefs>();
    final cs = Theme.of(context).colorScheme;

    Widget block(String title, List<Widget> rows) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Column(children: rows),
          ),
        ]);

    Widget row(String key, String title, String subtitle) => SwitchListTile(
          title: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
          value: prefs.value(key),
          onChanged: (v) => prefs.set(key, v),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Notification settings', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
      body: ListView(padding: const EdgeInsets.only(bottom: 32), children: [
        block('Transactions', [
          row('budget', 'Budget alerts', 'Warn me when a budget reaches 80% or is exceeded'),
          const Divider(height: 1),
          row('recurring', 'Recurring transactions', 'Tell me when a recurring transaction is created'),
        ]),
        block('Non-transactions', [
          row('tips', 'Tips & insights', 'Occasional tips to manage your money better'),
          const Divider(height: 1),
          row('updates', 'App updates', 'News about new features'),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Text(
            'These settings control in-app alerts. Push notifications will be available in a future version.',
            style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant),
          ),
        ),
      ]),
    );
  }
}
