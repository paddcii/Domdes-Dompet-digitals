import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/state/finance_provider.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/recurring.dart';
import '../../data/models/tx_type.dart';
import '../../data/services/recurring_service.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/sheet.dart';
import '../../l10n/app_l10n.dart';
import '../../shared/widgets/tr_text.dart';

class RecurringScreen extends StatelessWidget {
  const RecurringScreen({super.key});

  Future<void> _edit(BuildContext context, {Recurring? item}) async {
    final f = context.read<FinanceProvider>();
    final result = await showFormSheet<Recurring>(context, builder: (_) => _RecurringForm(item: item));
    if (result == null) return;
    try {
      await f.saveRecurring(result);
    } catch (e) {
      if (context.mounted) showSnack(context, context.tr('Failed to save recurring transaction: {error}', {'error': e}));
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = context.watch<FinanceProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi berulang')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(context),
        icon: const Icon(Icons.add),
        label: const Text('Berulang'),
      ),
      body: f.recurring.isEmpty
          ? const EmptyState(
              icon: Icons.event_repeat,
              text: 'Belum ada transaksi berulang.\nContoh: internet Rp300.000 setiap tanggal 10.',
            )
          : ListView(padding: const EdgeInsets.only(bottom: 96), children: [
              for (final r in f.recurring)
                ListTile(
                  leading: Icon(r.type == TxType.income ? Icons.south_west : Icons.north_east),
                  title: Text(r.title),
                  subtitle: Text(context.tr('{amount} • every {day} • {category} • {wallet}', {'amount': Fmt.rp(r.amount), 'day': r.dayOfMonth, 'category': context.tr(r.categoryName ?? ''), 'wallet': context.tr(r.walletName ?? '')})),
                  onTap: () => _edit(context, item: r),
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                    Switch(value: r.active, onChanged: (v) => f.setRecurringActive(r.id!, v)),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        if (await confirmDialog(context, context.tr('Delete "{name}"? Transactions already created will not be deleted.', {'name': r.title}))) {
                          await f.deleteRecurring(r.id!);
                        }
                      },
                    ),
                  ]),
                ),
            ]),
    );
  }
}

class _RecurringForm extends StatefulWidget {
  final Recurring? item;
  const _RecurringForm({this.item});

  @override
  State<_RecurringForm> createState() => _RecurringFormState();
}

class _RecurringFormState extends State<_RecurringForm> {
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _day = TextEditingController();
  late TxType _type;
  int? _categoryId;
  int? _walletId;
  String? _error;

  @override
  void initState() {
    super.initState();
    final r = widget.item;
    final f = context.read<FinanceProvider>();
    _type = r?.type ?? TxType.expense;
    _categoryId = r?.categoryId;
    _walletId = r?.walletId ?? (f.wallets.isNotEmpty ? f.wallets.first.id : null);
    _title.text = r?.title ?? '';
    if (r != null) _amount.text = Fmt.number(r.amount);
    _day.text = '${r?.dayOfMonth ?? DateTime.now().day}';
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _day.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    final amount = Fmt.parseInt(_amount.text) ?? 0;
    final day = Fmt.parseInt(_day.text) ?? 0;
    if (title.isEmpty) return setState(() => _error = 'Nama wajib diisi');
    if (amount <= 0) return setState(() => _error = 'Nominal harus lebih dari 0');
    if (_categoryId == null) return setState(() => _error = 'Pilih kategori');
    if (_walletId == null) return setState(() => _error = 'Pilih dompet (buat dulu di menu Dompet)');
    if (day < 1 || day > 31) return setState(() => _error = 'Tanggal harus antara 1 dan 31');

    // Mulai bulan ini bila tanggalnya belum lewat, jika sudah lewat mulai bulan depan.
    final now = DateTime.now();
    final start = widget.item?.startYm ??
        RecurringService.ymOf(day >= now.day ? DateTime(now.year, now.month) : DateTime(now.year, now.month + 1));

    Navigator.pop(
      context,
      Recurring(
        id: widget.item?.id,
        title: title,
        type: _type,
        amount: amount,
        categoryId: _categoryId!,
        walletId: _walletId!,
        dayOfMonth: day,
        startYm: start,
        lastGenerated: widget.item?.lastGenerated,
        active: widget.item?.active ?? true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final f = context.watch<FinanceProvider>();
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(widget.item == null ? 'Transaksi berulang baru' : 'Ubah transaksi berulang',
          style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      Row(children: [
        ChoiceChip(
          label: const Text('Pengeluaran'),
          selected: _type == TxType.expense,
          onSelected: (_) => setState(() {
            _type = TxType.expense;
            _categoryId = null;
          }),
        ),
        const SizedBox(width: 8),
        ChoiceChip(
          label: const Text('Pemasukan'),
          selected: _type == TxType.income,
          onSelected: (_) => setState(() {
            _type = TxType.income;
            _categoryId = null;
          }),
        ),
      ]),
      const SizedBox(height: 16),
      TextField(controller: _title, textCapitalization: TextCapitalization.sentences, decoration: inputDeco(context, 'Nama (mis. Internet)')),
      const SizedBox(height: 16),
      TextField(
        controller: _amount,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, ThousandsFormatter()],
        decoration: inputDeco(context, 'Nominal', prefix: 'Rp '),
      ),
      const SizedBox(height: 16),
      DropdownButtonFormField<int>(
        key: ValueKey('rcat-$_type-$_categoryId'),
        initialValue: _categoryId,
        decoration: inputDeco(context, 'Kategori'),
        items: [for (final c in f.categoriesOf(_type)) DropdownMenuItem(value: c.id, child: Text(c.name))],
        onChanged: (v) => setState(() => _categoryId = v),
      ),
      const SizedBox(height: 16),
      DropdownButtonFormField<int>(
        key: ValueKey('rwal-$_walletId'),
        initialValue: _walletId,
        decoration: inputDeco(context, 'Dompet'),
        items: [for (final w in f.wallets) DropdownMenuItem(value: w.id, child: Text(w.name))],
        onChanged: (v) => setState(() => _walletId = v),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _day,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(2)],
        decoration: inputDeco(context, 'Tanggal tiap bulan (1–31)'),
        onSubmitted: (_) => _save(),
      ),
      if (_error != null)
        Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ),
      const SizedBox(height: 20),
      FilledButton(onPressed: _save, child: const Text('Simpan')),
    ]);
  }
}
