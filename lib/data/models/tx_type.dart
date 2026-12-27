enum TxType { income, expense }

TxType txTypeFrom(String s) => s == 'income' ? TxType.income : TxType.expense;
