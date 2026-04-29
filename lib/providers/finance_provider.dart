import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/expense.dart';
import '../models/loan.dart';
import '../models/deposit.dart'; // ১. নতুন ইমপোর্ট
import '../services/storage_service.dart';

class FinanceProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  double _balance = 0.0;
  List<Expense> _expenses = [];
  List<Loan> _loans = [];
  List<Deposit> _deposits = []; // ২. নতুন লিস্ট

  double get balance => _balance;
  List<Expense> get expenses => List.unmodifiable(_expenses);
  List<Loan> get loans => List.unmodifiable(_loans);
  List<Deposit> get deposits => List.unmodifiable(_deposits); // ৩. গেটার

  final _uuid = Uuid();

  Future<void> loadAll() async {
    final b = await _storage.loadBalance();
    _balance = b ?? 0.0;

    final expMaps = await _storage.loadExpenses();
    _expenses = expMaps.map((m) => Expense.fromMap(m)).toList();

    final loanMaps = await _storage.loadLoans();
    _loans = loanMaps.map((m) => Loan.fromMap(m)).toList();

    // ৪. ডিপোজিট লোড করা
    final depositMaps = await _storage.loadDeposits();
    _deposits = depositMaps.map((m) => Deposit.fromMap(m)).toList();

    notifyListeners();
  }

  Future<void> setInitialBalance(double value) async {
    _balance = value;
    await _persist(); // _persist কল করা হলো যাতে সব সেভ হয়
    notifyListeners();
  }

  // ৫. টাকা অ্যাড করার নতুন ফাংশন (হিস্ট্রি সহ)
  Future<void> addMoney(double amount) async {
    if (amount <= 0) return;

    final d = Deposit(
      id: _uuid.v4(),
      amount: amount,
      date: DateTime.now(),
    );

    _deposits.insert(0, d); // লিস্টের শুরুতে যোগ
    _balance += amount; // ব্যালেন্স বাড়ানো

    await _persist();
    notifyListeners();
  }

  // ৬. ডিপোজিট ডিলিট করার অপশন (যদি লাগে)
  Future<void> deleteDeposit(String id) async {
    final idx = _deposits.indexWhere((d) => d.id == id);
    if (idx == -1) return;

    final removed = _deposits.removeAt(idx);
    _balance -= removed.amount; // ব্যালেন্স থেকে টাকা কমিয়ে দেওয়া

    await _persist();
    notifyListeners();
  }

  // ... (addExpense, editExpense, deleteExpense, Loans ফাংশনগুলো আগের মতোই থাকবে) ...
  // শুধু নিচে addExpense কপি পেস্ট করবেন না, আগের কোডই রাখুন।

  Future<void> addExpense(DateTime date, double amount, {String note = '', String category = 'General'}) async {
    final e = Expense(id: _uuid.v4(), date: date, amount: amount, note: note, category: category);
    _expenses.insert(0, e);
    _balance -= amount;
    await _persist();
    notifyListeners();
  }

  Future<void> editExpense(String id, {DateTime? date, double? amount, String? note, String? category}) async {
    final idx = _expenses.indexWhere((x) => x.id == id);
    if (idx == -1) return;
    final old = _expenses[idx];
    if (amount != null) {
      _balance += old.amount - amount;
      old.amount = amount;
    }
    if (date != null) old.date = date;
    if (note != null) old.note = note;
    if (category != null) old.category = category;
    await _persist();
    notifyListeners();
  }

  Future<void> deleteExpense(String id) async {
    final idx = _expenses.indexWhere((x) => x.id == id);
    if (idx == -1) return;
    final removed = _expenses.removeAt(idx);
    _balance += removed.amount;
    await _persist();
    notifyListeners();
  }

  // Loans Methods (No change needed, keep as is)
  Future<void> addLoan(String person, double amount, DateTime date, {String note = ''}) async {
    final l = Loan(id: _uuid.v4(), person: person, amount: amount, date: date, note: note);
    _loans.insert(0, l);
    await _persist();
    notifyListeners();
  }

  Future<void> editLoan(String id, {String? person, double? amount, DateTime? date, String? note}) async {
    final idx = _loans.indexWhere((x) => x.id == id);
    if (idx == -1) return;
    final old = _loans[idx];
    if (person != null) old.person = person;
    if (amount != null) old.amount = amount;
    if (date != null) old.date = date;
    if (note != null) old.note = note;
    await _persist();
    notifyListeners();
  }

  Future<void> deleteLoan(String id) async {
    final idx = _loans.indexWhere((x) => x.id == id);
    if (idx == -1) return;
    _loans.removeAt(idx);
    await _persist();
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storage.saveBalance(_balance);
    await _storage.saveExpenses(_expenses.map((e) => e.toMap()).toList());
    await _storage.saveLoans(_loans.map((l) => l.toMap()).toList());
    // ৭. ডিপোজিট সেভ করা
    await _storage.saveDeposits(_deposits.map((d) => d.toMap()).toList());
  }
}