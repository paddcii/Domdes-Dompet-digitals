import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/state/auth_provider.dart';
import '../../core/state/theme_provider.dart';
import '../../data/database/database_helper.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/language_sheet.dart';
import '../../l10n/app_l10n.dart';
import '../../shared/widgets/tr_text.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AuthProvider>().refreshBiometric();
    });
  }

  Future<void> _createPin(AuthProvider auth) async {
    final p1 = await PinDialog.ask(context, 'Buat PIN baru');
    if (p1 == null || !mounted) return;
    final p2 = await PinDialog.ask(context, 'Ulangi PIN');
    if (p2 == null || !mounted) return;
    if (p1 != p2) {
      showSnack(context, 'PIN tidak sama, coba lagi.');
      return;
    }
    try {
      await auth.setPin(p1);
      if (mounted) showSnack(context, 'PIN aktif');
    } catch (e) {
      if (mounted) showSnack(context, context.tr('PIN failed to save: {error}', {'error': e}));
    }
  }

  Future<bool> _verify(AuthProvider auth) async {
    final old = await PinDialog.ask(context, 'Masukkan PIN saat ini');
    if (old == null) return false;
    final ok = await auth.verifyPin(old);
    if (!ok && mounted) showSnack(context, 'PIN salah');
    return ok;
  }

  Future<void> _backup() async {
    try {
      final path = await DatabaseHelper.instance.backup();
      if (mounted) showSnack(context, context.tr('Backup saved: {path}', {'path': path}));
    } catch (e) {
      if (mounted) showSnack(context, context.tr('Backup failed: {error}', {'error': e}));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = context.watch<ThemeProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(children: [
        const SectionHeader('Tampilan'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto), label: Text('Sistem')),
              ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode), label: Text('Siang')),
              ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode), label: Text('Malam')),
            ],
            selected: {theme.mode},
            onSelectionChanged: (s) => theme.setMode(s.first),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text('Sistem mengikuti pengaturan siang/malam di HP.', style: Theme.of(context).textTheme.bodySmall),
        ),
        ListTile(
          leading: const Icon(Icons.language),
          title: const Text('Language'),
          subtitle: Text(currentLanguageLabel(context)),
          onTap: () => showLanguageSheet(context),
        ),
        const SectionHeader('Keamanan'),
        SwitchListTile(
          secondary: const Icon(Icons.lock_outline),
          title: const Text('Kunci dengan PIN'),
          subtitle: const Text('Aplikasi meminta PIN saat dibuka dan setelah ditinggalkan 30 detik'),
          value: auth.hasPin,
          onChanged: (on) async {
            if (on) {
              await _createPin(auth);
            } else if (await _verify(auth)) {
              await auth.removePin();
            }
          },
        ),
        if (auth.hasPin)
          ListTile(
            leading: const Icon(Icons.password),
            title: const Text('Ubah PIN'),
            onTap: () async {
              if (!await _verify(auth) || !mounted) return;
              await _createPin(auth);
            },
          ),
        SwitchListTile(
          secondary: const Icon(Icons.fingerprint),
          title: const Text('Buka dengan biometrik'),
          subtitle: Text(!auth.hasPin
              ? 'Aktifkan PIN terlebih dahulu'
              : (auth.biometricAvailable
                  ? 'Sidik jari / wajah (PIN tetap sebagai cadangan)'
                  : 'Belum ada sidik jari/wajah terdaftar di HP ini. Daftarkan dulu di Pengaturan HP.')),
          value: auth.biometricEnabled,
          onChanged: (auth.hasPin && auth.biometricAvailable)
              ? (on) async {
                  if (on) {
                    final err = await auth.enableBiometric();
                    if (err != null && mounted) showSnack(context, err);
                  } else {
                    await auth.setBiometric(false);
                  }
                }
              : null,
        ),
        const SectionHeader('Data'),
        ListTile(
          leading: const Icon(Icons.backup),
          title: const Text('Backup database lokal'),
          subtitle: const Text('Salin database ke folder privat aplikasi (tanpa foto struk)'),
          onTap: _backup,
        ),
        const ListTile(
          leading: Icon(Icons.cloud_off),
          title: Text('Cloud sync'),
          subtitle: Text('Belum tersedia — direncanakan setelah versi offline stabil'),
        ),
      ]),
    );
  }
}

/// Dialog PIN yang memiliki controller sendiri (aman dari error "used after dispose").
class PinDialog extends StatefulWidget {
  final String title;
  const PinDialog({super.key, required this.title});

  static Future<String?> ask(BuildContext context, String title) =>
      showDialog<String>(context: context, builder: (_) => PinDialog(title: title));

  @override
  State<PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<PinDialog> {
  final _c = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _ok() {
    if (_c.text.length != AppConstants.pinLength) {
      setState(() => _error = context.tr('PIN must be {n} digits', {'n': AppConstants.pinLength}));
      return;
    }
    Navigator.pop(context, _c.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _c,
        autofocus: true,
        obscureText: true,
        keyboardType: TextInputType.number,
        maxLength: AppConstants.pinLength,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: inputDeco(context, context.tr('{n} digits', {'n': AppConstants.pinLength})).copyWith(counterText: '', errorText: _error == null ? null : context.tr(_error!)),
        onSubmitted: (_) => _ok(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(onPressed: _ok, child: const Text('OK')),
      ],
    );
  }
}
