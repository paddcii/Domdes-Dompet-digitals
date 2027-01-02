import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/state/auth_provider.dart';
import '../../shared/widgets/common.dart';
import '../../l10n/app_l10n.dart';
import '../../shared/widgets/tr_text.dart';

/// Menutup seluruh aplikasi dengan layar kunci saat PIN aktif.
class LockGate extends StatefulWidget {
  final Widget child;
  const LockGate({super.key, required this.child});

  @override
  State<LockGate> createState() => _LockGateState();
}

class _LockGateState extends State<LockGate> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final auth = context.read<AuthProvider>();
    if (state == AppLifecycleState.paused) auth.onPaused();
    if (state == AppLifecycleState.resumed) auth.onResumed();
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Stack(children: [
      widget.child,
      if (!auth.ready || auth.locked)
        Positioned.fill(
          child: Overlay(initialEntries: [OverlayEntry(builder: (_) => const LockScreen())]),
        ),
    ]);
  }
}

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.ready && auth.biometricEnabled && auth.biometricAvailable) auth.unlockWithBiometric();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit(String value) async {
    if (value.length < AppConstants.pinLength) return;
    final ok = await context.read<AuthProvider>().unlockWithPin(value);
    if (!ok && mounted) {
      setState(() => _error = 'PIN salah');
      _controller.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final page = Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: auth.ready
                ? Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.lock_outline, size: 56),
                    const SizedBox(height: 16),
                    const Text('Masukkan PIN', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: 220,
                      child: TextField(
                        controller: _controller,
                        autofocus: true,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: AppConstants.pinLength,
                        style: const TextStyle(fontSize: 24, letterSpacing: 8),
                        decoration: inputDeco(context, 'PIN').copyWith(counterText: '', errorText: _error == null ? null : context.tr(_error!)),
                        onChanged: _submit,
                      ),
                    ),
                    if (auth.biometricEnabled && auth.biometricAvailable) ...[
                      const SizedBox(height: 16),
                      TextButton.icon(
                        onPressed: auth.unlockWithBiometric,
                        icon: const Icon(Icons.fingerprint),
                        label: const Text('Gunakan biometrik'),
                      ),
                    ],
                  ])
                : const CircularProgressIndicator(),
          ),
        ),
      ),
    );
    return page;
  }
}
