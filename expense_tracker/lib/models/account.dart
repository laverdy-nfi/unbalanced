enum AccountType {
  asset,
  liability,
  income,
  expense,
}

class Account {
  final String id;
  final String name;
  final AccountType type;
  final double balance;

  Account({
    required this.id,
    required this.name,
    required this.type,
    this.balance = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type.name, // Storing as string
      'balance': balance,
    };
  }

  factory Account.fromMap(String id, Map<String, dynamic> map) {
    return Account(
      id: id,
      name: map['name'] ?? '',
      type: AccountType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => AccountType.asset,
      ),
      balance: (map['balance'] ?? 0.0).toDouble(),
    );
  }
}
