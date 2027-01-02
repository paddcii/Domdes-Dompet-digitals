import 'package:flutter/material.dart' hide Text;

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/transaction.dart';
import '../../data/models/tx_type.dart';
import '../../l10n/app_l10n.dart';
import '../widgets/tr_text.dart';

class TransactionTile extends StatelessWidget {
  final FinanceTransaction tx;
  final VoidCallback? onTap;
  const TransactionTile({super.key, required this.tx, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isIncome = tx.type == TxType.income;
    final color = Color(tx.categoryColor ?? 0xFF757575);
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        child: Icon(AppConstants.icon(tx.categoryIcon), color: color),
      ),
      title: Text(tx.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text('${context.tr(tx.categoryName ?? '')} • ${context.tr(tx.walletName ?? '')}', maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
        if (tx.receiptId != null) const Padding(padding: EdgeInsets.only(right: 6), child: Icon(Icons.attach_file, size: 16)),
        Text(
          '${isIncome ? '+' : '-'}${Fmt.rp(tx.amount)}',
          style: TextStyle(fontWeight: FontWeight.w600, color: isIncome ? AppTheme.incomeOf(context) : AppTheme.expenseOf(context)),
        ),
      ]),
    );
  }
}
