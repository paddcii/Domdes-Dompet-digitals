import 'dart:ui' show PathMetric;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart' hide Text;
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/state/account_provider.dart';
import '../../core/state/finance_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_range.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/budget.dart';
import '../../data/models/tx_filter.dart';
import '../../data/models/tx_type.dart';
import '../../shared/widgets/async_data.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/domde_logo.dart';
import '../analytics/analytics_calculator.dart';
import '../auth/logout.dart';
import '../transactions/transaction_form_screen.dart';
import '../../l10n/app_l10n.dart';
import '../../shared/widgets/tr_text.dart';

/// Beranda: header + tab Insights / Transactions / Growth sesuai desain Figma.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 1;
  bool _hideBalance = true;

  @override
  Widget build(BuildContext context) {
    final account = context.watch<AccountProvider>();
    return Scaffold(
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: _Header(name: account.displayName),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: _Tabs(selected: _tab, onChanged: (i) => setState(() => _tab = i)),
          ),
          Expanded(
            child: switch (_tab) {
              0 => const _InsightsTab(),
              1 => _TransactionsTab(hidden: _hideBalance, onToggleHidden: () => setState(() => _hideBalance = !_hideBalance)),
              _ => const _GrowthTab(),
            },
          ),
        ]),
      ),
    );
  }
}

// ───────────────────────── Header & tabs ─────────────────────────

class _Header extends StatelessWidget {
  final String name;
  const _Header({required this.name});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(children: [
      Row(children: [
        const DomdeLogo(size: 28, color: AppTheme.purple, outlined: true),
        const Spacer(),
        _SquareButton(icon: Icons.settings_outlined, onTap: () => Navigator.pushNamed(context, AppRoutes.profile)),
        const SizedBox(width: 8),
        _SquareButton(icon: Icons.logout, onTap: () => confirmLogout(context)),
      ]),
      const SizedBox(height: 14),
      Row(children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: cs.outlineVariant, width: 1.5)),
          child: Icon(Icons.person_outline, color: cs.onSurface),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(context.tr('Hi, {name}', {'name': name}), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
        _LabeledIcon(icon: Icons.notifications_none, label: 'Notifications', onTap: () => Navigator.pushNamed(context, AppRoutes.notifications)),
        const SizedBox(width: 14),
        _LabeledIcon(icon: Icons.receipt_long_outlined, label: 'Receipt', onTap: () => Navigator.pushNamed(context, AppRoutes.scan)),
      ]),
    ]);
  }
}

class _SquareButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _SquareButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(10), border: Border.all(color: cs.outlineVariant)),
        child: Icon(icon, size: 19, color: cs.onSurface),
      ),
    );
  }
}

class _LabeledIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _LabeledIcon({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 21),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 9.5)),
      ]),
    );
  }
}

class _Tabs extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onChanged;
  const _Tabs({required this.selected, required this.onChanged});

  static const _labels = ['Insights', 'Transactions', 'Growth'];

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outlineVariant),
      ),
      child: Row(children: [
        for (var i = 0; i < _labels.length; i++)
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == selected ? AppTheme.lime : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Text(
                  _labels[i],
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: i == selected ? FontWeight.w800 : FontWeight.w500,
                    color: i == selected ? AppTheme.ink : cs.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onAction;
  const _SectionTitle(this.title, {this.action, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
      child: Row(children: [
        Expanded(child: Text(title, style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800))),
        if (action != null)
          GestureDetector(
            onTap: onAction,
            child: Text(action!,
                style: const TextStyle(fontSize: 12.5, color: AppTheme.orange, fontWeight: FontWeight.w600, decoration: TextDecoration.underline, decorationColor: AppTheme.orange)),
          ),
      ]),
    );
  }
}

class _BorderedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  const _BorderedCard({required this.child, this.padding = const EdgeInsets.all(14), this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: cs.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: cs.outlineVariant)),
          child: child,
        ),
      ),
    );
  }
}

// ───────────────────────── Tab: Transactions ─────────────────────────

class _TxData {
  final List<double> daily;
  final List<BudgetInfo> budgets;
  const _TxData(this.daily, this.budgets);
}

class _TransactionsTab extends StatefulWidget {
  final bool hidden;
  final VoidCallback onToggleHidden;
  const _TransactionsTab({required this.hidden, required this.onToggleHidden});

  @override
  State<_TransactionsTab> createState() => _TransactionsTabState();
}

class _TransactionsTabState extends State<_TransactionsTab> {
  final _pager = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  Future<_TxData> _load(FinanceProvider f) async {
    final now = DateTime.now();
    final r = DateRange.month(now);
    final txs = await f.fetch(TxFilter(from: r.start, to: r.end));
    final days = DateUtils.getDaysInMonth(now.year, now.month);
    return _TxData(AnalyticsCalculator.dailyExpense(txs, days), await f.budgetInfos());
  }

  @override
  Widget build(BuildContext context) {
    final f = context.watch<FinanceProvider>();
    final cs = Theme.of(context).colorScheme;
    // Halaman 0 = total semua dompet, berikutnya satu halaman per dompet.
    final cards = <_BalanceCardData>[
      _BalanceCardData('Your financial activity', 'Primary', f.totalBalance),
      for (final w in f.wallets) _BalanceCardData(w.name, w.type, w.balance),
    ];

    return AsyncData<_TxData>(
      dep: f.version,
      load: () => _load(f),
      builder: (context, d) {
        final hasData = d.daily.any((v) => v > 0);
        return ListView(padding: const EdgeInsets.only(bottom: 32), children: [
          const _SectionTitle('Financial activity'),
          SizedBox(
            height: 132,
            child: PageView.builder(
              controller: _pager,
              itemCount: cards.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _BalanceCard(data: cards[i], hidden: widget.hidden, onToggle: widget.onToggleHidden),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < cards.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: i == _page ? 14 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: i == _page ? AppTheme.purple : cs.outlineVariant,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ]),
          _SectionTitle('Your Grafict in month', action: 'See All', onAction: () => Navigator.pushNamed(context, AppRoutes.transactions)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: SizedBox(height: 150, child: _MonthLineChart(values: d.daily, empty: !hasData)),
          ),
          _SectionTitle('Budgets for you', action: 'See All', onAction: () => Navigator.pushNamed(context, AppRoutes.budgets)),
          SizedBox(
            height: 148,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                if (d.budgets.isEmpty)
                  _LimeCard(
                    pill: Fmt.monthShort(DateTime.now()),
                    title: 'Set your first budget',
                    subtitle: 'Limit your monthly spending per category.',
                    onTap: () => Navigator.pushNamed(context, AppRoutes.budgets),
                  ),
                for (final b in d.budgets)
                  _LimeCard(
                    pill: Fmt.monthShort(DateTime.now()),
                    title: context.tr('{name} budget', {'name': context.tr(b.name)}),
                    subtitle: b.exceeded
                        ? context.tr('Over the limit by {amount}', {'amount': Fmt.rp(-b.remaining)})
                        : context.tr('{pct}% used • {amount} left', {'pct': (b.ratio * 100).round(), 'amount': Fmt.rp(b.remaining)}),
                    progress: b.ratio,
                    onTap: () => Navigator.pushNamed(context, AppRoutes.budgets),
                  ),
              ],
            ),
          ),
          const _SectionTitle('Quick actions'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(children: [
              Expanded(
                child: _DashedAction(
                  icon: Icons.edit_note,
                  label: 'Add transaction',
                  onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const TransactionFormScreen())),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _DashedAction(
                  icon: Icons.document_scanner_outlined,
                  label: 'Scan receipt',
                  onTap: () => Navigator.pushNamed(context, AppRoutes.scan),
                ),
              ),
            ]),
          ),
        ]);
      },
    );
  }
}

class _BalanceCardData {
  final String title;
  final String badge;
  final int balance;
  const _BalanceCardData(this.title, this.badge, this.balance);
}

class _BalanceCard extends StatelessWidget {
  final _BalanceCardData data;
  final bool hidden;
  final VoidCallback onToggle;
  const _BalanceCard({required this.data, required this.hidden, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(gradient: AppTheme.purpleGradient, borderRadius: BorderRadius.circular(18)),
      child: Stack(children: [
        Positioned(
          right: -34,
          bottom: -46,
          child: Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.13))),
        ),
        Positioned(
          right: 36,
          bottom: -20,
          child: Container(width: 54, height: 54, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.10))),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: Text(data.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(10)),
                child: Text(data.badge, style: const TextStyle(color: AppTheme.purple, fontSize: 10.5, fontWeight: FontWeight.w700)),
              ),
            ]),
            const Spacer(),
            Text('Balance in rupiah', style: TextStyle(color: Colors.white.withValues(alpha: 0.78), fontSize: 11.5)),
            const SizedBox(height: 2),
            Row(children: [
              Flexible(
                child: Text(
                  hidden ? 'Rp********' : Fmt.rp(data.balance),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onToggle,
                child: Icon(hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Colors.white, size: 20),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}

class _MonthLineChart extends StatelessWidget {
  final List<double> values;
  final bool empty;
  const _MonthLineChart({required this.values, required this.empty});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final n = values.length;
    var maxY = 0.0;
    var maxX = 1;
    for (var i = 0; i < n; i++) {
      if (values[i] > maxY) {
        maxY = values[i];
        maxX = i + 1;
      }
    }
    const hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));

    return Stack(alignment: Alignment.center, children: [
      LineChart(
        LineChartData(
          minX: 1,
          maxX: n.toDouble(),
          minY: 0,
          maxY: maxY <= 0 ? 1 : maxY * 1.25,
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: hidden,
            rightTitles: hidden,
            topTitles: hidden,
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 24,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final i = value.round();
                  if (i != 1 && i % 5 != 0) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('$i', style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant)),
                  );
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [for (var i = 0; i < n; i++) FlSpot((i + 1).toDouble(), values[i])],
              isCurved: true,
              curveSmoothness: 0.25,
              color: AppTheme.cyan,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: true, checkToShowDot: (spot, barData) => maxY > 0 && spot.x == maxX.toDouble()),
              belowBarData: BarAreaData(show: true, color: AppTheme.purple.withValues(alpha: 0.08)),
            ),
          ],
        ),
      ),
      if (empty) Text('No spending recorded this month', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
    ]);
  }
}

class _LimeCard extends StatelessWidget {
  final String pill;
  final String title;
  final String subtitle;
  final double? progress;
  final VoidCallback onTap;
  const _LimeCard({required this.pill, required this.title, required this.subtitle, this.progress, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Material(
        color: AppTheme.lime,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: SizedBox(
            width: 250,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.7), borderRadius: BorderRadius.circular(10)),
                  child: Text(pill, style: const TextStyle(color: AppTheme.ink, fontSize: 10.5, fontWeight: FontWeight.w700)),
                ),
                const Spacer(),
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppTheme.ink, fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: AppTheme.ink.withValues(alpha: 0.72), fontSize: 12)),
                if (progress != null) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress!.clamp(0, 1).toDouble(),
                      minHeight: 6,
                      color: AppTheme.purple,
                      backgroundColor: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _DashedAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: CustomPaint(
        painter: _DashedBorderPainter(color: AppTheme.cyan, radius: 14),
        child: SizedBox(
          height: 108,
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, size: 28, color: AppTheme.purple),
            const SizedBox(height: 8),
            Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: cs.onSurface)),
          ]),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double radius;
  const _DashedBorderPainter({required this.color, required this.radius});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (final PathMetric m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + 5), paint);
        d += 9;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter old) => old.color != color || old.radius != radius;
}

// ───────────────────────── Tab: Insights ─────────────────────────

class _InsData {
  final int income;
  final int expense;
  final List<CategoryTotal> cats;
  final bool hasAny;
  const _InsData(this.income, this.expense, this.cats, this.hasAny);
}

class _InsightsTab extends StatelessWidget {
  const _InsightsTab();

  Future<_InsData> _load(FinanceProvider f) async {
    final r = DateRange.month(DateTime.now());
    final txs = await f.fetch(TxFilter(from: r.start, to: r.end));
    var income = 0;
    for (final t in txs) {
      if (t.type == TxType.income) income += t.amount;
    }
    return _InsData(income, AnalyticsCalculator.totalExpense(txs), AnalyticsCalculator.byCategory(txs), txs.isNotEmpty);
  }

  String _d(DateTime d) => Fmt.date(d);

  @override
  Widget build(BuildContext context) {
    final f = context.watch<FinanceProvider>();
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final period = context.tr('Period {from} - {to}', {'from': _d(DateTime(now.year, now.month, 1)), 'to': _d(now)});

    return AsyncData<_InsData>(
      dep: f.version,
      load: () => _load(f),
      builder: (context, d) {
        return ListView(padding: const EdgeInsets.only(bottom: 32), children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(children: [
              const Text('Your financial recap', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.w800)),
              const SizedBox(width: 6),
              const Icon(Icons.info, size: 16, color: AppTheme.orange),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRoutes.analytics),
                child: const Text('See More',
                    style: TextStyle(fontSize: 12.5, color: AppTheme.orange, fontWeight: FontWeight.w600, decoration: TextDecoration.underline, decorationColor: AppTheme.orange)),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Text(period, style: TextStyle(fontSize: 11.5, color: cs.onSurfaceVariant)),
          ),
          if (!d.hasAny)
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 120, 32, 0),
              child: Column(children: [
                const Text('There were no transaction data yet', textAlign: TextAlign.center, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  'Add funds to your accounts and start making transactions! You\'ll find your financial recap here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant, height: 1.4),
                ),
              ]),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Row(children: [
                Expanded(child: _StatTile(label: 'Income', value: Fmt.rp(d.income), color: AppTheme.incomeOf(context))),
                const SizedBox(width: 10),
                Expanded(child: _StatTile(label: 'Expense', value: Fmt.rp(d.expense), color: AppTheme.expenseOf(context))),
                const SizedBox(width: 10),
                Expanded(child: _StatTile(label: 'Net', value: Fmt.rp(d.income - d.expense), color: AppTheme.purple)),
              ]),
            ),
            const _SectionTitle('Top categories'),
            for (final c in d.cats.take(5))
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: _BorderedCard(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      CircleAvatar(radius: 5, backgroundColor: Color(c.color)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                      Text(Fmt.rp(c.total), style: const TextStyle(fontWeight: FontWeight.w700)),
                    ]),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: d.expense == 0 ? 0 : c.total / d.expense,
                        minHeight: 6,
                        color: Color(c.color),
                        backgroundColor: cs.surfaceContainer,
                      ),
                    ),
                  ]),
                ),
              ),
          ],
        ]);
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatTile({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return _BorderedCard(
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant)),
        const SizedBox(height: 4),
        FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800, color: color))),
      ]),
    );
  }
}

// ───────────────────────── Tab: Growth ─────────────────────────

class _GrowthTab extends StatelessWidget {
  const _GrowthTab();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    void soon() => showSnack(context, 'Coming soon');

    return ListView(padding: const EdgeInsets.fromLTRB(16, 4, 16, 32), children: [
      const Text('Start growing your assets to do your Domde.', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800)),
      const SizedBox(height: 4),
      Text('Choose a savings or investment that suits you.', style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
      const SizedBox(height: 16),
      _GrowthCard(icon: Icons.savings_outlined, title: 'Budgets', subtitle: 'Set monthly limits per category', onTap: () => Navigator.pushNamed(context, AppRoutes.budgets)),
      _GrowthCard(icon: Icons.event_repeat, title: 'Recurring transactions', subtitle: 'Bills and subscriptions on autopilot', onTap: () => Navigator.pushNamed(context, AppRoutes.recurring)),
      _GrowthCard(icon: Icons.flag_outlined, title: 'Savings goals', subtitle: 'Track progress toward what you want', soon: true, onTap: soon),
      _GrowthCard(icon: Icons.trending_up, title: 'Investments', subtitle: 'Grow your money over time', soon: true, onTap: soon),
    ]);
  }
}

class _GrowthCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool soon;
  final VoidCallback onTap;
  const _GrowthCard({required this.icon, required this.title, required this.subtitle, this.soon = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _BorderedCard(
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: AppTheme.lime.withValues(alpha: soon ? 0.45 : 1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: AppTheme.ink),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
            ]),
          ),
          if (soon)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: cs.surfaceContainer, borderRadius: BorderRadius.circular(8)),
              child: Text('Soon', style: TextStyle(fontSize: 10.5, color: cs.onSurfaceVariant, fontWeight: FontWeight.w600)),
            )
          else
            Icon(Icons.chevron_right, color: cs.onSurfaceVariant),
        ]),
      ),
    );
  }
}
