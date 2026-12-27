import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/state/account_provider.dart';
import '../../shared/widgets/common.dart';

/// Konfirmasi lalu keluar. Data di HP tidak dihapus.
Future<void> confirmLogout(BuildContext context) async {
  final account = context.read<AccountProvider>();
  final nav = Navigator.of(context);
  final ok = await confirmDialog(context, 'Log out? Your data stays safely on this device.', action: 'Log Out');
  if (!ok) return;
  await account.signOut();
  nav.pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
}
