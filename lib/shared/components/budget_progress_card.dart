import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/budget.dart';

Color budgetColor(BuildContext c, BudgetInfo i) =>
    i.exceeded ? AppTheme.expenseOf(c) : (i.warning ? Colors.orange : AppTheme.incomeOf(c));

class BudgetProgressCard extends StatelessWidget {
  final BudgetInfo info;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  const BudgetProgressCard({super.key, required this.info, this.onTap, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final color = budgetColor(context, info);
    final cat = info.category;
    final pct = (info.ratio * 100).round();
    final status = info.exceeded
        ? 'Melewati batas ${Fmt.rp(-info.remaining)}'
        : (info.warning ? 'Hampir habis — sisa ${Fmt.rp(info.remaining)}' : 'Sisa ${Fmt.rp(info.remaining)}');

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Icon(AppConstants.icon(cat?.icon), color: Color(cat?.color ?? 0xFF757575)),
              const SizedBox(width: 12),
              Expanded(child: Text(info.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16))),
              Text('$pct%', style: TextStyle(color: color, fontWeight: FontWeight.bold)),
              if (onDelete != null) IconButton(icon: const Icon(Icons.delete_outline), onPressed: onDelete),
            ]),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(value: info.ratio.clamp(0, 1).toDouble(), minHeight: 10, color: color),
            ),
            const SizedBox(height: 8),
            Text('${Fmt.rp(info.spent)} dari ${Fmt.rp(info.budget.limit)}'),
            Text(status, style: TextStyle(color: color, fontSize: 12)),
          ]),
        ),
      ),
    );
  }
}
