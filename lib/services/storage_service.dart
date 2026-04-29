// lib/services/storage_service.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  // ───────────────────────────────────────────
  // 1. BALANCE
  // ───────────────────────────────────────────
  Future<void> saveBalance(double balance) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('balance', balance);
  }

  Future<double?> loadBalance() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble('balance');
  }

  // ───────────────────────────────────────────
  // 2. EXPENSES
  // ───────────────────────────────────────────
  Future<void> saveExpenses(List<Map<String, dynamic>> expenses) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('expenses', json.encode(expenses));
  }

  Future<List<Map<String, dynamic>>> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('expenses');
    if (data == null) return [];

    // Decode JSON list to List<Map>
    return List<Map<String, dynamic>>.from(json.decode(data));
  }

  // ───────────────────────────────────────────
  // 3. LOANS
  // ───────────────────────────────────────────
  Future<void> saveLoans(List<Map<String, dynamic>> loans) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('loans', json.encode(loans));
  }

  Future<List<Map<String, dynamic>>> loadLoans() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('loans');
    if (data == null) return [];

    return List<Map<String, dynamic>>.from(json.decode(data));
  }

  // ───────────────────────────────────────────
  // 4. DEPOSITS (NEW: ADDED MONEY HISTORY)
  // ───────────────────────────────────────────
  Future<void> saveDeposits(List<Map<String, dynamic>> deposits) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('deposits', json.encode(deposits));
  }

  Future<List<Map<String, dynamic>>> loadDeposits() async {
    final prefs = await SharedPreferences.getInstance();
    final String? data = prefs.getString('deposits');
    if (data == null) return [];

    return List<Map<String, dynamic>>.from(json.decode(data));
  }
}