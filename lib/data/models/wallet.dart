class Wallet {
  final int? id;
  final String name;
  final String type;
  final int initialBalance;
  final int color;

  /// Saldo saat ini (saldo awal + pemasukan - pengeluaran).
  final int balance;

  const Wallet({
    this.id,
    required this.name,
    required this.type,
    this.initialBalance = 0,
    this.color = 0xFF00796B,
    int? balance,
  }) : balance = balance ?? initialBalance;

  factory Wallet.fromMap(Map<String, Object?> m) {
    final init = (m['initial_balance'] as num).toInt();
    return Wallet(
      id: m['id'] as int,
      name: m['name'] as String,
      type: m['type'] as String,
      initialBalance: init,
      color: (m['color'] as num).toInt(),
      balance: (m['balance'] as num?)?.toInt() ?? init,
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'type': type,
        'initial_balance': initialBalance,
        'color': color,
      };
}
