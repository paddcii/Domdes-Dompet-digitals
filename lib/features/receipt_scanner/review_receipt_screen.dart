import 'dart:io';

import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/state/finance_provider.dart';
import '../../core/state/notification_prefs.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/parsed_receipt.dart';
import '../../data/models/transaction.dart';
import '../../data/models/tx_type.dart';
import '../../data/services/category_suggester.dart';
import '../../data/services/receipt_storage.dart';
import '../../shared/widgets/common.dart';
import '../../l10n/app_l10n.dart';
import '../../shared/widgets/tr_text.dart';

class _ItemRow {
  final TextEditingController name;
  final TextEditingController qty;
  final TextEditingController price;

  _ItemRow(String n, int q, int p)
      : name = TextEditingController(text: n),
        qty = TextEditingController(text: '$q'),
        price = TextEditingController(text: p == 0 ? '' : Fmt.number(p));

  void dispose() {
    name.dispose();
    qty.dispose();
    price.dispose();
  }
}

/// Halaman Review Receipt: pengguna mengoreksi hasil OCR sebelum disimpan.
class ReviewReceiptScreen extends StatefulWidget {
  final String imagePath;
  final ParsedReceipt parsed;
  const ReviewReceiptScreen({super.key, required this.imagePath, required this.parsed});

  @override
  State<ReviewReceiptScreen> createState() => _ReviewReceiptScreenState();
}

class _ReviewReceiptScreenState extends State<ReviewReceiptScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _merchant;
  late final TextEditingController _total;
  final _rows = <_ItemRow>[];
  late DateTime _date;
  int? _categoryId;
  int? _walletId;
  String? _suggested;
  bool _saving = false;
  final _hints = <String>[];

  @override
  void initState() {
    super.initState();
    final p = widget.parsed;
    final f = context.read<FinanceProvider>();
    _merchant = TextEditingController(text: p.merchant);
    _total = TextEditingController(text: p.total == 0 ? '' : Fmt.number(p.total));
    _date = p.date ?? DateTime.now();
    for (final it in p.items) {
      _rows.add(_ItemRow(it.name, it.qty, it.price));
    }

    final expense = f.categoriesOf(TxType.expense);
    _suggested = CategorySuggester.suggest(p.merchant, p.items.map((e) => e.name).toList());
    final wanted = _suggested ?? AppConstants.fallbackExpenseCategory;
    for (final c in expense) {
      if (c.name == wanted) _categoryId = c.id;
    }
    _categoryId ??= expense.isNotEmpty ? expense.last.id : null;
    _walletId = f.wallets.isNotEmpty ? f.wallets.first.id : null;

    if (p.merchant.isEmpty) _hints.add('Nama toko tidak terbaca');
    if (p.date == null) _hints.add('Tanggal tidak terbaca (dipakai hari ini)');
    if (p.total == 0) _hints.add('Total tidak terbaca');
    if (p.items.isEmpty) _hints.add('Item tidak terbaca');
  }

  @override
  void dispose() {
    _merchant.dispose();
    _total.dispose();
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  int get _itemsSum => _rows.fold(0, (s, r) => s + (Fmt.parseInt(r.price.text) ?? 0));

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
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    final f = context.read<FinanceProvider>();
    final prefs = context.read<NotificationPrefs>();
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      final items = <TransactionItem>[
        for (final r in _rows)
          if (r.name.text.trim().isNotEmpty && (Fmt.parseInt(r.price.text) ?? 0) > 0)
            TransactionItem(name: r.name.text.trim(), qty: Fmt.parseInt(r.qty.text) ?? 1, price: Fmt.parseInt(r.price.text)!),
      ];
      final savedPath = await ReceiptStorage.save(widget.imagePath);
      final alert = await f.addTransaction(
        FinanceTransaction(
          type: TxType.expense,
          amount: Fmt.parseInt(_total.text)!,
          categoryId: _categoryId!,
          walletId: _walletId!,
          merchant: _merchant.text.trim(),
          note: widget.parsed.receiptNo == null ? '' : context.tr('Receipt no. {no}', {'no': widget.parsed.receiptNo}),
          date: _date,
        ),
        items: items,
        receiptPath: savedPath,
        rawText: widget.parsed.rawText,
      );
      nav.pop(true);
      messenger.showSnackBar(SnackBar(content: Text((prefs.budgetAlerts ? alert : null) ?? 'Struk berhasil disimpan')));
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        showSnack(context, context.tr('Failed to save: {error}', {'error': e}));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = context.watch<FinanceProvider>();
    final cats = f.categoriesOf(TxType.expense);
    final total = Fmt.parseInt(_total.text) ?? 0;
    final mismatch = _rows.isNotEmpty && _itemsSum != total;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Review struk'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pop(context, false),
            icon: const Icon(Icons.refresh),
            label: const Text('Foto ulang'),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          if (_hints.isNotEmpty)
            Card(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Periksa kembali:', style: TextStyle(fontWeight: FontWeight.w600)),
                  for (final h in _hints) Text('• ${context.tr(h)}'),
                  const SizedBox(height: 4),
                  const Text('Isi manual di bawah, atau tekan "Foto ulang" untuk hasil lebih baik.'),
                ]),
              ),
            ),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(File(widget.imagePath), height: 160, fit: BoxFit.cover),
          ),
          const SizedBox(height: 16),
          TextFormField(controller: _merchant, decoration: inputDeco(context, 'Nama toko')),
          const SizedBox(height: 16),
          TextFormField(
            controller: _total,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly, ThousandsFormatter()],
            decoration: inputDeco(context, 'Total', prefix: 'Rp '),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            onChanged: (_) => setState(() {}),
            validator: (v) => (Fmt.parseInt(v ?? '') ?? 0) <= 0 ? context.tr('Total belum terbaca, isi manual') : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            key: ValueKey('rc-$_categoryId'),
            initialValue: _categoryId,
            decoration: inputDeco(context, 'Kategori', hint: _suggested == null ? null : context.tr('Suggested: {name}', {'name': context.tr(_suggested!)})),
            items: [for (final c in cats) DropdownMenuItem(value: c.id, child: Text(c.name))],
            onChanged: (v) => setState(() => _categoryId = v),
            validator: (v) => v == null ? context.tr('Pilih kategori') : null,
          ),
          if (_suggested != null)
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 4),
              child: Text(context.tr('Auto suggestion: {name} (you can change it)', {'name': context.tr(_suggested!)}), style: Theme.of(context).textTheme.bodySmall),
            ),
          const SizedBox(height: 16),
          DropdownButtonFormField<int>(
            key: ValueKey('rw-$_walletId'),
            initialValue: _walletId,
            decoration: inputDeco(context, 'Sumber dana'),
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
          SectionHeader(context.tr('Items ({count})', {'count': _rows.length}), trailing: TextButton.icon(
            onPressed: () => setState(() => _rows.add(_ItemRow('', 1, 0))),
            icon: const Icon(Icons.add),
            label: const Text('Tambah'),
          )),
          if (_rows.isEmpty)
            const Padding(padding: EdgeInsets.all(8), child: Text('Tidak ada item terbaca. Total tetap bisa disimpan.')),
          for (var i = 0; i < _rows.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 5, child: TextField(controller: _rows[i].name, decoration: inputDeco(context, 'Item'))),
                const SizedBox(width: 8),
                SizedBox(
                  width: 52,
                  child: TextField(
                    controller: _rows[i].qty,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: inputDeco(context, 'Qty'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 4,
                  child: TextField(
                    controller: _rows[i].price,
                    keyboardType: TextInputType.number,
                    inputFormatters: [ThousandsFormatter()],
                    decoration: inputDeco(context, 'Harga'),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _rows.removeAt(i).dispose()),
                ),
              ]),
            ),
          if (mismatch)
            Card(
              color: Theme.of(context).colorScheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(context.tr('Item total {items} differs from the total {total}. Please check again (there may be a discount, tax, or a misread).', {'items': Fmt.rp(_itemsSum), 'total': Fmt.rp(total)})),
              ),
            ),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('Teks hasil OCR'),
            children: [SelectableText(widget.parsed.rawText, style: const TextStyle(fontFamily: 'monospace', fontSize: 12))],
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _saving ? null : _save,
            icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.check),
            label: const Text('Simpan transaksi'),
          ),
        ]),
      ),
    );
  }
}
