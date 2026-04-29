import 'package:flutter/foundation.dart';

class Expense {
  final String id;
  DateTime date;
  double amount;
  String note;
  String category;

  Expense({
    required this.id,
    required this.date,
    required this.amount,
    this.note = '',
    this.category = 'General',
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'date': date.toIso8601String(),
    'amount': amount,
    'note': note,
    'category': category,
  };

  factory Expense.fromMap(Map<String, dynamic> m) => Expense(
    id: m['id'],
    date: DateTime.parse(m['date']),
    amount: (m['amount'] as num).toDouble(),
    note: m['note'] ?? '',
    category: m['category'] ?? 'General',
  );
}
