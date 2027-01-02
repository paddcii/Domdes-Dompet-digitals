import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/routes/app_routes.dart';
import '../../core/state/account_provider.dart';
import '../../core/state/auth_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/sheet.dart';
import '../auth/logout.dart';
import '../../shared/widgets/language_sheet.dart';
import '../../l10n/app_l10n.dart';
import '../../shared/widgets/tr_text.dart';

/// "Profile and settings": header mint, kartu biometrik, dan daftar menu.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _editProfile(BuildContext context) async {
    final account = context.read<AccountProvider>();
    final result = await showFormSheet<(String, String)>(context, builder: (_) => _EditProfileForm(name: account.name, email: account.email));
    if (result != null) await account.updateProfile(name: result.$1, email: result.$2);
  }

  Future<void> _invite(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: context.tr('Try Domde — track your money and scan receipts easily!')));
    if (context.mounted) showSnack(context, 'Invite message copied');
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final account = context.watch<AccountProvider>();
    final auth = context.watch<AuthProvider>();
    final headerColor = isDark ? const Color(0xFF16302D) : AppTheme.mint;

    return Scaffold(
      backgroundColor: isDark ? cs.surface : AppTheme.bg,
      body: ListView(padding: EdgeInsets.zero, children: [
        Stack(clipBehavior: Clip.none, children: [
          SizedBox(
            height: 250,
            child: Stack(children: [
              Positioned.fill(child: CustomPaint(painter: _HeaderPainter(headerColor, isDark))),
              SafeArea(
                bottom: false,
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
                    child: Row(children: [
                      IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
                      const Text('Profile and settings', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                  const SizedBox(height: 6),
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: cs.surface,
                    child: Icon(Icons.person_outline, size: 30, color: cs.onSurface),
                  ),
                  const SizedBox(height: 8),
                  Text(account.displayName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                ]),
              ),
            ]),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: -46,
            child: _BiometricCard(active: auth.biometricEnabled, onTap: () => Navigator.pushNamed(context, AppRoutes.settings)),
          ),
        ]),
        const SizedBox(height: 62),
        _MenuGroup(children: [
          _MenuRow(icon: Icons.edit_outlined, label: 'Profile & data', onTap: () => _editProfile(context)),
          _MenuRow(icon: Icons.card_giftcard, label: 'Invite your friends', onTap: () => _invite(context)),
        ]),
        _MenuGroup(children: [
          _MenuRow(icon: Icons.account_circle_outlined, label: 'App', onTap: () => Navigator.pushNamed(context, AppRoutes.settings)),
          _MenuRow(icon: Icons.notifications_none, label: 'Notification settings', onTap: () => Navigator.pushNamed(context, AppRoutes.notifications)),
          _MenuRow(icon: Icons.language, label: 'Language', onTap: () => showLanguageSheet(context)),
          _MenuRow(icon: Icons.account_balance_wallet_outlined, label: 'Wallets', onTap: () => Navigator.pushNamed(context, AppRoutes.wallets)),
          _MenuRow(icon: Icons.savings_outlined, label: 'Budgets', onTap: () => Navigator.pushNamed(context, AppRoutes.budgets)),
          _MenuRow(icon: Icons.event_repeat, label: 'Recurring transactions', onTap: () => Navigator.pushNamed(context, AppRoutes.recurring)),
          _MenuRow(icon: Icons.insights_outlined, label: 'Statistics', onTap: () => Navigator.pushNamed(context, AppRoutes.analytics)),
        ]),
        _MenuGroup(children: [
          _MenuRow(
            icon: Icons.info_outline,
            label: 'About',
            onTap: () => showAboutDialog(
              context: context,
              applicationName: AppConstants.appName,
              applicationVersion: AppConstants.appVersion,
              children: const [Text('Personal finance tracker with receipt scanning. Your data is stored on this device.')],
            ),
          ),
        ]),
        const SizedBox(height: 14),
        Center(
          child: TextButton(
            onPressed: () => confirmLogout(context),
            child: const Text('Log Out', style: TextStyle(color: AppTheme.orange, fontWeight: FontWeight.w700, fontSize: 14)),
          ),
        ),
        const SizedBox(height: 24),
      ]),
    );
  }
}

class _HeaderPainter extends CustomPainter {
  final Color color;
  final bool dark;
  const _HeaderPainter(this.color, this.dark);

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRect(Offset.zero & s, Paint()..color = color);
    final overlay = Paint()..color = (dark ? Colors.white : Colors.white).withValues(alpha: dark ? 0.05 : 0.35);
    canvas.drawCircle(Offset(s.width * 1.02, s.height * 0.1), s.width * 0.42, overlay);
    canvas.drawCircle(Offset(-s.width * 0.08, s.height * 0.55), s.width * 0.3, overlay);
  }

  @override
  bool shouldRepaint(covariant _HeaderPainter old) => old.color != color || old.dark != dark;
}

class _BiometricCard extends StatelessWidget {
  final bool active;
  final VoidCallback onTap;
  const _BiometricCard({required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      elevation: 1.5,
      shadowColor: Colors.black26,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(Icons.face_retouching_natural, size: 26, color: cs.onSurface),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(active ? 'Biometrics are active' : 'Let\'s activate your biometrics',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 4),
                if (active)
                  Text('You can unlock Domde with your fingerprint or face.', style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant, height: 1.35))
                else
                  Text.rich(
                    TextSpan(
                      style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant, height: 1.35),
                      children: [
                        TextSpan(text: context.tr('Have a faster and more secure way to login with your fingerprints and face ID. ')),
                        TextSpan(text: context.tr('Activate here.'), style: const TextStyle(color: AppTheme.purple, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _MenuGroup extends StatelessWidget {
  final List<Widget> children;
  const _MenuGroup({required this.children});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Column(children: [
        for (var i = 0; i < children.length; i++) ...[
          children[i],
          if (i != children.length - 1) Divider(height: 1, indent: 52, color: cs.outlineVariant.withValues(alpha: 0.7)),
        ],
      ]),
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuRow({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(children: [
          Icon(icon, color: AppTheme.orange, size: 21),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
        ]),
      ),
    );
  }
}

class _EditProfileForm extends StatefulWidget {
  final String name;
  final String email;
  const _EditProfileForm({required this.name, required this.email});

  @override
  State<_EditProfileForm> createState() => _EditProfileFormState();
}

class _EditProfileFormState extends State<_EditProfileForm> {
  late final TextEditingController _name = TextEditingController(text: widget.name);
  late final TextEditingController _email = TextEditingController(text: widget.email);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Profile & data', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      TextField(controller: _name, textCapitalization: TextCapitalization.words, decoration: inputDeco(context, 'Name')),
      const SizedBox(height: 14),
      TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: inputDeco(context, 'Email')),
      const SizedBox(height: 20),
      FilledButton(onPressed: () => Navigator.pop(context, (_name.text, _email.text)), child: const Text('Save')),
    ]);
  }
}
