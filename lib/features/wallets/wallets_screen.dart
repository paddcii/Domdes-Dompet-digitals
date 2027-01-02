import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_constants.dart';
import '../../core/state/finance_provider.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/wallet.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/sheet.dart';
import '../../l10n/app_l10n.dart';
import '../../shared/widgets/tr_text.dart';

class WalletsScreen extends StatelessWidget {
  const WalletsScreen({super.key});

  Future<void> _edit(BuildContext context, {Wallet? wallet}) async {
    final f = context.read<FinanceProvider>();
    final result = await showFormSheet<Wallet>(context, builder: (_) => _WalletForm(wallet: wallet));
    if (result == null) return;
    try {
      await f.saveWallet(result);
    } catch (e) {
      if (context.mounted) showSnack(context, context.tr('Failed to save wallet: {error}', {'error': e}));
    }
  }

  Future<void> _delete(BuildContext context, Wallet w) async {
    final f = context.read<FinanceProvider>();
    if (!await confirmDialog(context, context.tr('Delete wallet "{name}"?', {'name': w.name}))) return;
    final ok = await f.deleteWallet(w.id!);
    if (!ok && context.mounted) showSnack(context, 'Dompet masih memiliki transaksi, tidak bisa dihapus.');
  }

  @override
  Widget build(BuildContext context) {
    final f = context.watch<FinanceProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Dompet')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add),
        label: const Text('Dompet'),
      ),
      body: ListView(padding: const EdgeInsets.only(bottom: 96), children: [
        Card(
          margin: const EdgeInsets.all(16),
          child: ListTile(
            title: const Text('Total semua dompet'),
            trailing: Text(Fmt.rp(f.totalBalance), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ),
        for (final w in f.wallets)
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Color(w.color).withValues(alpha: 0.15),
              child: Icon(AppConstants.walletIcon(w.type), color: Color(w.color)),
            ),
            title: Text(w.name),
            subtitle: Text(w.type),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(Fmt.rp(w.balance), style: const TextStyle(fontWeight: FontWeight.w600)),
              IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _delete(context, w)),
            ]),
            onTap: () => _edit(context, wallet: w),
          ),
      ]),
    );
  }
}

class _WalletForm extends StatefulWidget {
  final Wallet? wallet;
  const _WalletForm({this.wallet});

  @override
  State<_WalletForm> createState() => _WalletFormState();
}

class _WalletFormState extends State<_WalletForm> {
  final _name = TextEditingController();
  final _balance = TextEditingController();
  late String _type;
  String? _error;

  @override
  void initState() {
    super.initState();
    final w = widget.wallet;
    _type = w?.type ?? AppConstants.walletTypes.first;
    _name.text = w?.name ?? '';
    if (w != null) _balance.text = Fmt.number(w.initialBalance);
  }

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  String get _hint => switch (_type) {
        'Bank' => 'mis. BCA, BRI, Mandiri',
        'E-Wallet' => 'mis. GoPay, OVO, DANA',
        'Kartu' => 'mis. Kartu kredit BNI',
        _ => 'mis. Dompet saku',
      };

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Nama dompet wajib diisi');
      return;
    }
    Navigator.pop(
      context,
      Wallet(
        id: widget.wallet?.id,
        name: name,
        type: _type,
        initialBalance: Fmt.parseInt(_balance.text) ?? 0,
        color: AppConstants.walletColor(_type),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(widget.wallet == null ? 'Dompet baru' : 'Ubah dompet', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final t in AppConstants.walletTypes)
          ChoiceChip(
            avatar: Icon(AppConstants.walletIcon(t), size: 18),
            label: Text(t),
            selected: _type == t,
            onSelected: (_) => setState(() => _type = t),
          ),
      ]),
      const SizedBox(height: 16),
      TextField(
        controller: _name,
        textCapitalization: TextCapitalization.words,
        decoration: inputDeco(context, 'Nama dompet', hint: _hint).copyWith(errorText: _error == null ? null : context.tr(_error!)),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _balance,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, ThousandsFormatter()],
        decoration: inputDeco(context, 'Saldo awal', prefix: 'Rp '),
        onSubmitted: (_) => _save(),
      ),
      const SizedBox(height: 20),
      FilledButton(onPressed: _save, child: const Text('Simpan')),
    ]);
  }
}
