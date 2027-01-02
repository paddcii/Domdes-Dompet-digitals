import 'package:flutter/material.dart' hide Text;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/state/finance_provider.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/budget.dart';
import '../../data/models/category.dart';
import '../../data/models/tx_type.dart';
import '../../shared/components/budget_progress_card.dart';
import '../../shared/widgets/async_data.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/sheet.dart';
import '../../l10n/app_l10n.dart';
import '../../shared/widgets/tr_text.dart';

class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  Future<void> _edit(BuildContext context, List<BudgetInfo> existing, {BudgetInfo? info}) async {
    final f = context.read<FinanceProvider>();
    final used = existing.map((b) => b.budget.categoryId).toSet();
    final options = f
        .categoriesOf(TxType.expense)
        .where((c) => info != null ? c.id == info.budget.categoryId : !used.contains(c.id))
        .toList();
    if (options.isEmpty) {
      showSnack(context, 'Semua kategori sudah punya budget.');
      return;
    }
    final result = await showFormSheet<(int, int)>(
      context,
      builder: (_) => _BudgetForm(
        options: options,
        categoryId: info?.budget.categoryId,
        limit: info?.budget.limit,
        editing: info != null,
      ),
    );
    if (result == null) return;
    try {
      await f.setBudget(result.$1, result.$2);
    } catch (e) {
      if (context.mounted) showSnack(context, context.tr('Failed to save budget: {error}', {'error': e}));
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = context.watch<FinanceProvider>();
    return AsyncData<List<BudgetInfo>>(
      dep: f.version,
      load: f.budgetInfos,
      builder: (context, list) => Scaffold(
        appBar: AppBar(
          title: const Text('Anggaran bulan ini'),
          actions: [
            IconButton(
              tooltip: context.tr('Tambah budget'),
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => _edit(context, list),
            ),
          ],
        ),
        body: list.isEmpty
            ? const EmptyState(
                icon: Icons.savings_outlined,
                text: 'Belum ada budget.\nBatasi pengeluaran per kategori, mis. Makanan Rp1.000.000/bulan.\n\nTekan + di kanan atas untuk menambah.',
              )
            : ListView(padding: const EdgeInsets.only(top: 8, bottom: 96), children: [
                for (final b in list)
                  BudgetProgressCard(
                    info: b,
                    onTap: () => _edit(context, list, info: b),
                    onDelete: () async {
                      if (await confirmDialog(context, context.tr('Delete budget {name}?', {'name': context.tr(b.name)}))) {
                        await f.deleteBudget(b.budget.id!);
                      }
                    },
                  ),
              ]),
      ),
    );
  }
}

class _BudgetForm extends StatefulWidget {
  final List<TxCategory> options;
  final int? categoryId;
  final int? limit;
  final bool editing;
  const _BudgetForm({required this.options, this.categoryId, this.limit, required this.editing});

  @override
  State<_BudgetForm> createState() => _BudgetFormState();
}

class _BudgetFormState extends State<_BudgetForm> {
  final _limit = TextEditingController();
  int? _categoryId;
  String? _error;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.categoryId ?? (widget.options.isNotEmpty ? widget.options.first.id : null);
    if (widget.limit != null) _limit.text = Fmt.number(widget.limit!);
  }

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  void _save() {
    final v = Fmt.parseInt(_limit.text) ?? 0;
    if (_categoryId == null) {
      setState(() => _error = 'Pilih kategori');
      return;
    }
    if (v <= 0) {
      setState(() => _error = 'Masukkan batas lebih dari 0');
      return;
    }
    Navigator.pop(context, (_categoryId!, v));
  }

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text(widget.editing ? 'Ubah budget' : 'Budget baru', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 16),
      DropdownButtonFormField<int>(
        key: ValueKey('bc-$_categoryId'),
        initialValue: _categoryId,
        decoration: inputDeco(context, 'Kategori'),
        items: [for (final c in widget.options) DropdownMenuItem(value: c.id, child: Text(c.name))],
        onChanged: widget.editing ? null : (v) => setState(() => _categoryId = v),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _limit,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, ThousandsFormatter()],
        decoration: inputDeco(context, 'Batas per bulan', prefix: 'Rp ').copyWith(errorText: _error == null ? null : context.tr(_error!)),
        onSubmitted: (_) => _save(),
      ),
      const SizedBox(height: 20),
      FilledButton(onPressed: _save, child: const Text('Simpan')),
    ]);
  }
}
