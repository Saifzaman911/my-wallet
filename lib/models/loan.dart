class Loan {
  final String id;
  String person;
  double amount;
  DateTime date;
  String note;

  Loan({
    required this.id,
    required this.person,
    required this.amount,
    required this.date,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'person': person,
    'amount': amount,
    'date': date.toIso8601String(),
    'note': note,
  };

  factory Loan.fromMap(Map<String, dynamic> m) => Loan(
    id: m['id'],
    person: m['person'],
    amount: (m['amount'] as num).toDouble(),
    date: DateTime.parse(m['date']),
    note: m['note'] ?? '',
  );
}
