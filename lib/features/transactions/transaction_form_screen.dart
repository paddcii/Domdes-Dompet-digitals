import 'dart:io';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/state/finance_provider.dart';
import '../../core/state/notification_prefs.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/transaction.dart';
import '../../data/models/tx_type.dart';
import '../../shared/widgets/common.dart';
import '../../l10n/app_l10n.dart';
import '../../shared/widgets/tr_text.dart';

/// Tambah transaksi baru, atau ubah transaksi yang sudah ada ([edit]).
class TransactionFormScreen extends StatefulWidget {
  final FinanceTransaction? edit;
  const TransactionFormScreen({super.key, this.edit});

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _merchant = TextEditingController();
  final _note = TextEditingController();
  late TxType _type;
  int? _categoryId;
  int? _walletId;
  late DateTime _date;
  List<TransactionItem> _items = [];

  @override
  void initState() {
    super.initState();
    final f = context.read<FinanceProvider>();
    final e = widget.edit;
    _type = e?.type ?? TxType.expense;
    _categoryId = e?.categoryId;
    _walletId = e?.walletId ?? (f.wallets.isNotEmpty ? f.wallets.first.id : null);
    _date = e?.date ?? DateTime.now();
    if (e != null) {
      _amount.text = Fmt.number(e.amount);
      _merchant.text = e.merchant;
      _note.text = e.note;
      if (e.id != null) {
        f.itemsOf(e.id!).then((v) {
          if (mounted) setState(() => _items = v);
        });
      }
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _merchant.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d != null) setState(() => _date = DateTime(d.year, d.month, d.day, _date.hour, _date.minute));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final f = context.read<FinanceProvider>();
    final prefs = context.read<NotificationPrefs>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final e = widget.edit;
    final tx = FinanceTransaction(
      id: e?.id,
      type: _type,
      amount: Fmt.parseInt(_amount.text)!,
      categoryId: _categoryId!,
      walletId: _walletId!,
      merchant: _merchant.text.trim(),
      note: _note.text.trim(),
      date: _date,
      receiptId: e?.receiptId,
      recurringId: e?.recurringId,
    );
    String? alert;
    if (e == null) {
      alert = await f.addTransaction(tx);
    } else {
      await f.updateTransaction(tx);
    }
    nav.pop();
    if (alert != null && prefs.budgetAlerts) messenger.showSnackBar(SnackBar(content: Text(alert)));
  }

  Future<void> _delete() async {
    final f = context.read<FinanceProvider>();
    final nav = Navigator.of(context);
    if (!await confirmDialog(context, 'Hapus transaksi ini?')) return;
    await f.deleteTransaction(widget.edit!.id!);
    nav.pop();
  }

  @override
  Widget build(BuildContext context) {
    final f = context.watch<FinanceProvider>();
    final cats = f.categoriesOf(_type);
    final e = widget.edit;

    return Scaffold(
      appBar: AppBar(
        title: Text(e == null ? 'Transaksi baru' : 'Ubah transaksi'),
        actions: [if (e != null) IconButton(icon: const Icon(Icons.delete_outline), onPressed: _delete)],
      ),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          SegmentedButton<TxType>(
            segments: const [
              ButtonSegment(value: TxType.expense, label: Text('Pengeluaran'), icon: Icon(Icons.north_east)),
              ButtonSegment(value: TxType.income, label: Text('Pemasukan'), icon: Icon(Icons.south_west)),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() {
              _type = s.first;
              _categoryId = null;
            }),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _amount,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, ThousandsFormatter()],
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            decoration: inputDeco(context, 'Nominal', prefix: 'Rp '),
            validator: (v) => (Fmt.parseInt(v ?? '') ?? 0) <= 0 ? context.tr('Masukkan nominal') : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            key: ValueKey('cat-$_type-$_categoryId'),
            initialValue: _categoryId,
            decoration: inputDeco(context, 'Kategori'),
            items: [for (final c in cats) DropdownMenuItem(value: c.id, child: Text(c.name))],
            onChanged: (v) => setState(() => _categoryId = v),
            validator: (v) => v == null ? context.tr('Pilih kategori') : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            key: ValueKey('wallet-$_walletId'),
            initialValue: _walletId,
            decoration: inputDeco(context, _type == TxType.expense ? 'Sumber dana' : 'Masuk ke dompet'),
            items: [for (final w in f.wallets) DropdownMenuItem(value: w.id, child: Text(w.name))],
            onChanged: (v) => setState(() => _walletId = v),
            validator: (v) => v == null ? context.tr('Pilih dompet') : null,
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: _pickDate,
            child: InputDecorator(
              decoration: inputDeco(context, 'Tanggal').copyWith(suffixIcon: const Icon(Icons.calendar_today)),
              child: Text(Fmt.date(_date)),
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(controller: _merchant, decoration: inputDeco(context, 'Toko / merchant (opsional)')),
          const SizedBox(height: 16),
          TextFormField(controller: _note, decoration: inputDeco(context, 'Catatan (opsional)'), maxLines: 2),
          if (_items.isNotEmpty) ...[
            const SectionHeader('Rincian item'),
            for (final it in _items)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(it.name),
                subtitle: it.qty > 1 ? Text(context.tr('{n} pcs', {'n': it.qty})) : null,
                trailing: Text(Fmt.rp(it.price)),
              ),
          ],
          if (e?.receiptPath != null) ...[
            const SectionHeader('Foto struk'),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(e!.receiptPath!),
                height: 260,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const ListTile(leading: Icon(Icons.broken_image), title: Text('Foto struk tidak ditemukan')),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton.icon(onPressed: _save, icon: const Icon(Icons.check), label: const Text('Simpan')),
        ]),
      ),
    );
  }
}
