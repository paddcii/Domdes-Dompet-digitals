import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/state/account_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/domde_logo.dart';
import '../../shared/widgets/language_sheet.dart';
import '../../l10n/app_l10n.dart';
import '../../shared/widgets/tr_text.dart';

/// Login / Sign Up. Saat ini akun bersifat lokal; tombol login sosial disiapkan
/// untuk integrasi Google/Facebook/Apple di versi mendatang.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;
  bool _showPassword = false;
  bool _remember = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    final account = context.read<AccountProvider>();
    _email.text = account.email;
    _remember = account.rememberMe;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _email.text.trim();
    if (!email.contains('@') || email.length < 3) {
      setState(() => _error = 'Enter a valid email address');
      return;
    }
    if (_password.text.isEmpty) {
      setState(() => _error = 'Enter your password');
      return;
    }
    if (_signUp && _name.text.trim().isEmpty) {
      setState(() => _error = 'Enter your name');
      return;
    }
    final nav = Navigator.of(context);
    await context.read<AccountProvider>().signIn(
          email: email,
          name: _signUp ? _name.text : null,
          remember: _remember,
        );
    nav.pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
  }

  Future<void> _continueWithoutAccount() async {
    final nav = Navigator.of(context);
    final account = context.read<AccountProvider>();
    await account.signIn(email: account.email, name: account.name, remember: true);
    nav.pushNamedAndRemoveUntil(AppRoutes.home, (_) => false);
  }

  void _social(String provider) => showSnack(context, AccountProvider.socialUnavailable(provider));

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 36, 24, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                tooltip: context.tr('Language'),
                icon: const Icon(Icons.language),
                onPressed: () => showLanguageSheet(context),
              ),
            ),
            const Center(child: DomdeLogo(size: 34, color: AppTheme.purple, outlined: true)),
            const SizedBox(height: 22),
            const Text('Get Started now',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('Create an account or log in to explore about our app',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
            const SizedBox(height: 22),
            _AuthTabs(signUp: _signUp, onChanged: (v) => setState(() {
                  _signUp = v;
                  _error = null;
                })),
            const SizedBox(height: 18),
            if (_signUp) ...[
              _Field(label: 'Name', controller: _name, hint: 'Your name', keyboard: TextInputType.name),
              const SizedBox(height: 14),
            ],
            _Field(label: 'Email', controller: _email, hint: 'you@example.com', keyboard: TextInputType.emailAddress),
            const SizedBox(height: 14),
            _Field(
              label: 'Password',
              controller: _password,
              hint: '••••••••',
              obscure: !_showPassword,
              suffix: IconButton(
                icon: Icon(_showPassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, size: 20),
                onPressed: () => setState(() => _showPassword = !_showPassword),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: TextStyle(color: cs.error, fontSize: 12.5)),
              ),
            const SizedBox(height: 10),
            Row(children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _remember,
                  visualDensity: VisualDensity.compact,
                  onChanged: (v) => setState(() => _remember = v ?? true),
                ),
              ),
              const SizedBox(width: 8),
              const Text('Remember me', style: TextStyle(fontSize: 12.5)),
              const Spacer(),
              GestureDetector(
                onTap: () => showSnack(context, 'Password reset isn\'t available yet. Your data is stored on this device.'),
                child: const Text('Forgot Password ?',
                    style: TextStyle(fontSize: 12.5, color: Color(0xFF2563EB), fontWeight: FontWeight.w500)),
              ),
            ]),
            const SizedBox(height: 18),
            _GradientButton(label: _signUp ? 'Sign Up' : 'Log In', onTap: _submit),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: Divider(color: cs.outlineVariant)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('Or login with', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
              ),
              Expanded(child: Divider(color: cs.outlineVariant)),
            ]),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: _SocialButton(onTap: () => _social('Google'), child: const _GoogleG())),
              const SizedBox(width: 12),
              Expanded(child: _SocialButton(onTap: () => _social('Facebook'), child: const _FacebookF())),
              const SizedBox(width: 12),
              Expanded(child: _SocialButton(onTap: () => _social('Apple'), child: const Icon(Icons.apple, size: 26))),
              const SizedBox(width: 12),
              Expanded(child: _SocialButton(onTap: () => _social('Phone'), child: const Icon(Icons.smartphone_outlined, size: 24))),
            ]),
            const SizedBox(height: 18),
            Center(
              child: TextButton(
                onPressed: _continueWithoutAccount,
                child: Text('Continue without account', style: TextStyle(color: cs.onSurfaceVariant, fontSize: 12.5)),
              ),
            ),
            Text(
              'Account login isn\'t connected yet — your data stays on this device.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
            ),
          ]),
        ),
      ),
    );
  }
}

class _AuthTabs extends StatelessWidget {
  final bool signUp;
  final ValueChanged<bool> onChanged;
  const _AuthTabs({required this.signUp, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    Widget tab(String label, bool selected, VoidCallback onTap) => Expanded(
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: selected ? cs.surface : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: selected ? Border.all(color: cs.outlineVariant) : null,
              ),
              alignment: Alignment.center,
              child: Text(label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? cs.onSurface : cs.onSurfaceVariant,
                  )),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(10)),
      child: Row(children: [
        tab('Log In', !signUp, () => onChanged(false)),
        tab('Sign Up', signUp, () => onChanged(true)),
      ]),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final bool obscure;
  final Widget? suffix;
  final TextInputType? keyboard;
  const _Field({required this.label, required this.controller, required this.hint, this.obscure = false, this.suffix, this.keyboard});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
      const SizedBox(height: 6),
      TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboard,
        style: const TextStyle(fontSize: 14),
        decoration: InputDecoration(
          hintText: hint,
          suffixIcon: suffix,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: cs.outlineVariant),
          ),
        ),
      ),
    ]);
  }
}

class _GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _GradientButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(gradient: AppTheme.purpleGradient, borderRadius: BorderRadius.circular(12)),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox(
            height: 50,
            child: Center(
              child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  const _SocialButton({required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        height: 54,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: child,
      ),
    );
  }
}

/// Aproksimasi ikon Google. Ganti dengan logo resmi (SVG) saat login Google diintegrasikan.
class _GoogleG extends StatelessWidget {
  const _GoogleG();

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (r) => const SweepGradient(
        colors: [Color(0xFFEA4335), Color(0xFFFBBC05), Color(0xFF34A853), Color(0xFF4285F4), Color(0xFFEA4335)],
      ).createShader(r),
      child: const Text('G', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: Colors.white)),
    );
  }
}

class _FacebookF extends StatelessWidget {
  const _FacebookF();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: Color(0xFF1877F2), shape: BoxShape.circle),
      child: const Text('f', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800, height: 1.1)),
    );
  }
}
