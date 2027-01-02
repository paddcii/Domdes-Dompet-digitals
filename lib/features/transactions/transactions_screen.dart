import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/state/finance_provider.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/transaction.dart';
import '../../data/models/tx_filter.dart';
import '../../data/models/tx_type.dart';
import '../../shared/components/transaction_tile.dart';
import '../../shared/widgets/async_data.dart';
import '../../shared/widgets/common.dart';
import 'transaction_form_screen.dart';
import '../../l10n/app_l10n.dart';
import '../../shared/widgets/tr_text.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  TxFilter _filter = const TxFilter();
  String _search = '';
  final _hidden = <int>{};

  void _openFilter() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FilterSheet(
        initial: _filter,
        onApply: (f) => setState(() => _filter = f.withSearch(_search)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final f = context.watch<FinanceProvider>();
    final active = _filter.hasAdvanced;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi'),
        actions: [
          IconButton(
            tooltip: context.tr('Tambah transaksi'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const TransactionFormScreen()),
            ),
            icon: const Icon(Icons.add_circle_outline),
          ),
          IconButton(
            onPressed: _openFilter,
            icon: Badge(isLabelVisible: active, smallSize: 8, child: const Icon(Icons.filter_list)),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SearchBar(
              hintText: 'Cari toko, catatan, kategori, item…',
              leading: const Icon(Icons.search),
              elevation: const WidgetStatePropertyAll(0),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
        ),
      ),
      body: AsyncData<List<FinanceTransaction>>(
        dep: Object.hash(f.version, _search, _filter),
        load: () => f.fetch(_filter.withSearch(_search)),
        builder: (context, all) {
          final list = all.where((t) => !_hidden.contains(t.id)).toList();
          if (list.isEmpty) {
            return const EmptyState(icon: Icons.search_off, text: 'Tidak ada transaksi yang cocok');
          }
          final children = <Widget>[];
          DateTime? lastDay;
          for (final t in list) {
            final day = DateTime(t.date.year, t.date.month, t.date.day);
            if (lastDay != day) {
              children.add(Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(Fmt.dayHeader(day), style: Theme.of(context).textTheme.labelLarge),
              ));
              lastDay = day;
            }
            children.add(Dismissible(
              key: ValueKey('tx-${t.id}'),
              direction: DismissDirection.endToStart,
              background: Container(
                color: Colors.red,
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 24),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              confirmDismiss: (_) => confirmDialog(context, context.tr('Delete transaction "{name}"?', {'name': t.title})),
              onDismissed: (_) {
                setState(() => _hidden.add(t.id!));
                f.deleteTransaction(t.id!);
              },
              child: TransactionTile(
                tx: t,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => TransactionFormScreen(edit: t)),
                ),
              ),
            ));
          }
          return ListView(padding: const EdgeInsets.only(bottom: 96), children: children);
        },
      ),
    );
  }
}

class _FilterSheet extends StatefulWidget {
  final TxFilter initial;
  final ValueChanged<TxFilter> onApply;
  const _FilterSheet({required this.initial, required this.onApply});

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  TxType? _type;
  int? _categoryId;
  int? _walletId;
  DateTime? _from;
  DateTime? _to; // eksklusif
  final _min = TextEditingController();
  final _max = TextEditingController();

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _type = i.type;
    _categoryId = i.categoryId;
    _walletId = i.walletId;
    _from = i.from;
    _to = i.to;
    if (i.minAmount != null) _min.text = Fmt.number(i.minAmount!);
    if (i.maxAmount != null) _max.text = Fmt.number(i.maxAmount!);
  }

  @override
  void dispose() {
    _min.dispose();
    _max.dispose();
    super.dispose();
  }

  Future<void> _pickRange() async {
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: (_from != null && _to != null)
          ? DateTimeRange(start: _from!, end: _to!.subtract(const Duration(days: 1)))
          : null,
    );
    if (r != null) {
      setState(() {
        _from = DateTime(r.start.year, r.start.month, r.start.day);
        _to = DateTime(r.end.year, r.end.month, r.end.day + 1);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = context.watch<FinanceProvider>();
    final cats = _type == null ? f.categories : f.categoriesOf(_type!);

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, MediaQuery.of(context).viewInsets.bottom + 16),
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Filter', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          Wrap(spacing: 8, children: [
            ChoiceChip(label: const Text('Semua'), selected: _type == null, onSelected: (_) => setState(() { _type = null; _categoryId = null; })),
            ChoiceChip(label: const Text('Pengeluaran'), selected: _type == TxType.expense, onSelected: (_) => setState(() { _type = TxType.expense; _categoryId = null; })),
            ChoiceChip(label: const Text('Pemasukan'), selected: _type == TxType.income, onSelected: (_) => setState(() { _type = TxType.income; _categoryId = null; })),
          ]),
          const SizedBox(height: 12),
          DropdownButtonFormField<int?>(
            key: ValueKey('fc-$_type-$_categoryId'),
            initialValue: _categoryId,
            decoration: inputDeco(context, 'Kategori'),
            items: [
              const DropdownMenuItem<int?>(value: null, child: Text('Semua kategori')),
              for (final c in cats) DropdownMenuItem<int?>(value: c.id, child: Text(c.name)),
            ],
            onChanged: (v) => setState(() => _categoryId = v),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int?>(
            key: ValueKey('fw-$_walletId'),
            initialValue: _walletId,
            decoration: inputDeco(context, 'Sumber dana'),
            items: [
              const DropdownMenuItem<int?>(value: null, child: Text('Semua dompet')),
              for (final w in f.wallets) DropdownMenuItem<int?>(value: w.id, child: Text(w.name)),
            ],
            onChanged: (v) => setState(() => _walletId = v),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickRange,
            icon: const Icon(Icons.date_range),
            label: Text(_from == null ? 'Semua tanggal' : '${Fmt.date(_from!)} – ${Fmt.date(_to!.subtract(const Duration(days: 1)))}'),
          ),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: TextField(controller: _min, keyboardType: TextInputType.number, inputFormatters: [ThousandsFormatter()], decoration: inputDeco(context, 'Nominal min', prefix: 'Rp '))),
            const SizedBox(width: 12),
            Expanded(child: TextField(controller: _max, keyboardType: TextInputType.number, inputFormatters: [ThousandsFormatter()], decoration: inputDeco(context, 'Nominal maks', prefix: 'Rp '))),
          ]),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  widget.onApply(const TxFilter());
                  Navigator.pop(context);
                },
                child: const Text('Reset'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: () {
                  widget.onApply(TxFilter(
                    type: _type,
                    categoryId: _categoryId,
                    walletId: _walletId,
                    from: _from,
                    to: _to,
                    minAmount: Fmt.parseInt(_min.text),
                    maxAmount: Fmt.parseInt(_max.text),
                  ));
                  Navigator.pop(context);
                },
                child: const Text('Terapkan'),
              ),
            ),
          ]),
        ]),
      ),
    );
  }
}
