class Deposit {
  final String id;
  final double amount;
  final DateTime date;

  Deposit({
    required this.id,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'amount': amount,
    'date': date.toIso8601String(),
  };

  factory Deposit.fromMap(Map<String, dynamic> m) => Deposit(
    id: m['id'],
    amount: (m['amount'] as num).toDouble(),
    date: DateTime.parse(m['date']),
  );
}