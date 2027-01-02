import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/state/finance_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_range.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/tx_filter.dart';
import '../../shared/components/expense_bar_chart.dart';
import '../../shared/widgets/async_data.dart';
import '../../shared/widgets/common.dart';
import 'analytics_calculator.dart';
import '../../l10n/app_l10n.dart';
import '../../shared/widgets/tr_text.dart';

class _Data {
  final int total;
  final int prevTotal;
  final double avgPerDay;
  final List<CategoryTotal> cats;
  final Map<String, int> prevCats;
  final List<double> daily;
  final List<MerchantStat> merchants;
  const _Data(this.total, this.prevTotal, this.avgPerDay, this.cats, this.prevCats, this.daily, this.merchants);
}

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

  bool get _isCurrent {
    final n = DateTime.now();
    return _month.year == n.year && _month.month == n.month;
  }

  Future<_Data> _load(FinanceProvider f) async {
    final cur = DateRange.month(_month);
    final prev = DateRange.month(DateTime(_month.year, _month.month - 1));
    final curTx = await f.fetch(TxFilter(from: cur.start, to: cur.end));
    final prevTx = await f.fetch(TxFilter(from: prev.start, to: prev.end));
    final dim = DateUtils.getDaysInMonth(_month.year, _month.month);
    final days = _isCurrent ? DateTime.now().day : dim;
    final total = AnalyticsCalculator.totalExpense(curTx);
    return _Data(
      total,
      AnalyticsCalculator.totalExpense(prevTx),
      days == 0 ? 0 : total / days,
      AnalyticsCalculator.byCategory(curTx),
      {for (final c in AnalyticsCalculator.byCategory(prevTx)) c.name: c.total},
      AnalyticsCalculator.dailyExpense(curTx, dim),
      AnalyticsCalculator.topMerchants(curTx),
    );
  }

  Widget _delta(int now, int before) {
    if (before == 0) {
      return Text(now == 0 ? '-' : 'baru', style: const TextStyle(color: Colors.grey));
    }
    final pct = ((now - before) / before * 100).round();
    final up = pct > 0;
    return Text(
      '${up ? '▲' : (pct < 0 ? '▼' : '•')} ${pct.abs()}%',
      style: TextStyle(color: up ? AppTheme.expenseOf(context) : (pct < 0 ? AppTheme.incomeOf(context) : Colors.grey), fontWeight: FontWeight.w600),
    );
  }

  @override
  Widget build(BuildContext context) {
    final f = context.watch<FinanceProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1))),
            SizedBox(width: 160, child: Text(Fmt.monthYear(_month), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600))),
            IconButton(icon: const Icon(Icons.chevron_right), onPressed: _isCurrent ? null : () => setState(() => _month = DateTime(_month.year, _month.month + 1))),
          ]),
        ),
      ),
      body: AsyncData<_Data>(
        dep: Object.hash(f.version, _month),
        load: () => _load(f),
        builder: (context, d) {
          if (d.total == 0 && d.prevTotal == 0) {
            return const EmptyState(icon: Icons.insights, text: 'Belum ada data pengeluaran untuk dianalisis');
          }
          final names = {...d.cats.map((c) => c.name), ...d.prevCats.keys};
          final curMap = {for (final c in d.cats) c.name: c.total};

          return ListView(padding: const EdgeInsets.only(bottom: 96), children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(children: [
                Expanded(child: _StatCard(label: 'Total pengeluaran', value: Fmt.rp(d.total), extra: _delta(d.total, d.prevTotal))),
                const SizedBox(width: 12),
                Expanded(child: _StatCard(label: 'Rata-rata / hari', value: Fmt.rp(d.avgPerDay.round()))),
              ]),
            ),
            if (d.prevTotal > 0)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(context.tr('Previous month: {value}', {'value': Fmt.rp(d.prevTotal)}), style: Theme.of(context).textTheme.bodySmall),
              ),
            const SectionHeader('Pengeluaran harian'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ExpenseBarChart(
                values: d.daily,
                labels: [for (var i = 0; i < d.daily.length; i++) (i == 0 || (i + 1) % 5 == 0) ? '${i + 1}' : ''],
              ),
            ),
            const SectionHeader('Berdasarkan kategori'),
            if (d.cats.isNotEmpty) ...[
              SizedBox(
                height: 200,
                child: PieChart(PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: [
                    for (final c in d.cats)
                      PieChartSectionData(
                        value: c.total.toDouble(),
                        color: Color(c.color),
                        radius: 58,
                        title: '${(c.total / d.total * 100).round()}%',
                        titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                  ],
                )),
              ),
              for (final c in d.cats)
                ListTile(
                  dense: true,
                  leading: CircleAvatar(radius: 6, backgroundColor: Color(c.color)),
                  title: Text(c.name),
                  trailing: Text(Fmt.rp(c.total)),
                ),
            ],
            const SectionHeader('Dibanding bulan lalu'),
            for (final n in names)
              ListTile(
                dense: true,
                title: Text(n),
                subtitle: Text(context.tr('This month {now} • previous {before}', {'now': Fmt.rp(curMap[n] ?? 0), 'before': Fmt.rp(d.prevCats[n] ?? 0)})),
                trailing: _delta(curMap[n] ?? 0, d.prevCats[n] ?? 0),
              ),
            const SectionHeader('Merchant paling sering'),
            if (d.merchants.isEmpty)
              const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Text('Isi nama toko pada transaksi untuk melihat statistik ini.')),
            for (final m in d.merchants)
              ListTile(
                dense: true,
                leading: const Icon(Icons.store),
                title: Text(m.name),
                subtitle: Text(context.tr('{n}x visits', {'n': m.visits})),
                trailing: Text(Fmt.rp(m.total)),
              ),
          ]);
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Widget? extra;
  const _StatCard({required this.label, required this.value, this.extra});

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 4),
            FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            if (extra != null) ...[const SizedBox(height: 4), extra!],
          ]),
        ),
      );
}
