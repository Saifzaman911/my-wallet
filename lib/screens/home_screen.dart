// lib/screens/home_screen.dart

import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/finance_provider.dart';
import '../models/expense.dart';
import '../models/deposit.dart'; // ⭐ নতুন: Deposit মডেল ইমপোর্ট
import '../theme.dart';
import 'loans_screen.dart';
import 'monthly_expenses_screen.dart';
import 'statistics_screen.dart'; // Statistics স্ক্রিন থাকলে ইমপোর্ট রাখুন

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  // Navigation State
  int _selectedIndex = 0;

  // Controllers for Home Tab
  final _balanceController = TextEditingController();
  final _currency = NumberFormat.currency(locale: 'en_US', symbol: '৳ ', decimalDigits: 2);

  TextStyle get _title => appTextTheme.titleLarge!;
  TextStyle get _subtitle => appTextTheme.bodySmall!;
  TextStyle get _heading => appTextTheme.displayMedium!;
  TextStyle get _label => appTextTheme.bodyMedium!;

  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _balanceController.dispose();
    _animController.dispose();
    super.dispose();
  }

  // ───────────────────────────────────────────
  // NAVIGATION LOGIC
  // ───────────────────────────────────────────
  void _onItemTapped(int index) {
    if (_selectedIndex == index) return;
    setState(() => _selectedIndex = index);
    _animController.forward(from: 0.0);
  }

  // ───────────────────────────────────────────
  // DIALOGS & SHEETS
  // ───────────────────────────────────────────

  // নতুন: টাকা জমার হিস্ট্রি দেখানোর ফাংশন
  void _showDepositHistory(BuildContext ctx) {
    showModalBottomSheet(
      context: ctx,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Consumer<FinanceProvider>(
          builder: (context, prov, _) {
            final deposits = prov.deposits;
            return Container(
              padding: const EdgeInsets.all(16),
              height: 400,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Added Money History', style: appTextTheme.titleLarge),
                  const SizedBox(height: 10),
                  Expanded(
                    child: deposits.isEmpty
                        ? Center(
                      child: Text(
                        "No history available",
                        style: appTextTheme.bodyMedium?.copyWith(color: Colors.grey),
                      ),
                    )
                        : ListView.separated(
                      itemCount: deposits.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (ctx, i) {
                        final d = deposits[i];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: jungleGreen.withOpacity(0.1),
                            child: const Icon(Icons.add, color: jungleGreen, size: 20),
                          ),
                          title: Text(
                            DateFormat.yMMMd().add_jm().format(d.date),
                            style: appTextTheme.bodyMedium,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '+ ৳${d.amount.toStringAsFixed(0)}',
                                style: const TextStyle(
                                    color: jungleGreen, fontWeight: FontWeight.bold),
                              ),
                              // ডিলেট বাটন
                              IconButton(
                                icon: const Icon(Icons.delete_outline, size: 20, color: Colors.grey),
                                onPressed: () => prov.deleteDeposit(d.id),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showSetBalanceDialog(BuildContext ctx, double current) {
    final prov = Provider.of<FinanceProvider>(ctx, listen: false);
    _balanceController.text = current.toStringAsFixed(2);

    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Edit Total Balance'),
        content: TextField(
          controller: _balanceController,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: 'Enter total amount',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final v = double.tryParse(_balanceController.text) ?? 0.0;
              prov.setInitialBalance(v);
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddMoneyDialog(BuildContext ctx, double current) {
    final prov = Provider.of<FinanceProvider>(ctx, listen: false);
    final _addCtrl = TextEditingController();

    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Add Money'),
        content: TextField(
          controller: _addCtrl,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: 'Amount to add',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final amt = double.tryParse(_addCtrl.text) ?? 0.0;
              // ⭐ আপডেট: সরাসরি ব্যালেন্স সেট না করে addMoney কল করা হচ্ছে যাতে হিস্ট্রিতে থাকে
              if (amt > 0) prov.addMoney(amt);
              Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showAddExpenseSheet(BuildContext ctx) {
    final prov = Provider.of<FinanceProvider>(ctx, listen: false);
    final _amountCtrl = TextEditingController();
    final _noteCtrl = TextEditingController();
    DateTime _date = DateTime.now();
    String _category = 'General';

    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(builder: (sheetCtx, setState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 12,
              left: 16,
              right: 16,
              top: 12,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: deepTeal.withOpacity(0.35),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 14),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Add Expense', style: _title),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Amount',
                      prefixText: '৳ ',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: _noteCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Note (optional)',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () async {
                            final d = await showDatePicker(
                              context: sheetCtx,
                              initialDate: _date,
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now(),
                            );
                            if (d != null) setState(() => _date = d);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: deepTeal.withOpacity(0.28)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Date', style: _subtitle),
                                Text(DateFormat.yMMMd().format(_date), style: _label),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _category,
                          items: const [
                            DropdownMenuItem(value: 'General', child: Text('General')),
                            DropdownMenuItem(value: 'Food', child: Text('Food')),
                            DropdownMenuItem(value: 'Transport', child: Text('Transport')),
                            DropdownMenuItem(value: 'Shopping', child: Text('Shopping')),
                            DropdownMenuItem(value: 'Bills', child: Text('Bills')),
                            DropdownMenuItem(value: 'Others', child: Text('Others')),
                          ],
                          onChanged: (v) => setState(() => _category = v ?? 'General'),
                          decoration: const InputDecoration(
                            labelText: 'Category',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  Row(
                    children: [
                      Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(sheetCtx), child: const Text('Cancel'))),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final amount = double.tryParse(_amountCtrl.text) ?? 0.0;
                            if (amount <= 0) {
                              ScaffoldMessenger.of(ctx)
                                  .showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
                              return;
                            }

                            prov.addExpense(_date, amount, note: _noteCtrl.text, category: _category);

                            Navigator.pop(sheetCtx);
                          },
                          child: const Text('Add Expense'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        });
      },
    );
  }

  void _showEditExpense(BuildContext ctx, Expense e) {
    final prov = Provider.of<FinanceProvider>(ctx, listen: false);

    final _amt = TextEditingController(text: e.amount.toString());
    final _note = TextEditingController(text: e.note);
    DateTime _date = e.date;
    String _category = e.category;

    showDialog(
      context: ctx,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          return AlertDialog(
            title: const Text('Edit Expense'),
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: _amt,
                    keyboardType: TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Amount', prefixText: '৳ '),
                  ),
                  const SizedBox(height: 8),

                  TextField(
                    controller: _note,
                    decoration: const InputDecoration(labelText: 'Note'),
                  ),
                  const SizedBox(height: 8),

                  DropdownButtonFormField<String>(
                    value: _category,
                    items: const [
                      DropdownMenuItem(value: 'General', child: Text('General')),
                      DropdownMenuItem(value: 'Food', child: Text('Food')),
                      DropdownMenuItem(value: 'Transport', child: Text('Transport')),
                      DropdownMenuItem(value: 'Shopping', child: Text('Shopping')),
                      DropdownMenuItem(value: 'Bills', child: Text('Bills')),
                      DropdownMenuItem(value: 'Others', child: Text('Others')),
                    ],
                    onChanged: (v) => setState(() => _category = v ?? 'General'),
                    decoration: const InputDecoration(labelText: 'Category'),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Text(DateFormat.yMMMd().format(_date)),
                      const Spacer(),
                      TextButton(
                        onPressed: () async {
                          final d = await showDatePicker(
                            context: ctx,
                            initialDate: _date,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (d != null) setState(() => _date = d);
                        },
                        child: const Text('Pick'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () {
                  final newAmt = double.tryParse(_amt.text) ?? e.amount;

                  prov.editExpense(
                    e.id,
                    amount: newAmt,
                    date: _date,
                    note: _note.text,
                    category: _category,
                  );

                  Navigator.pop(ctx);
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  // ───────────────────────────────────────────
  // BUILD HOME TAB CONTENT
  // ───────────────────────────────────────────
  Widget _buildHomeTab(BuildContext context) {
    final prov = Provider.of<FinanceProvider>(context);
    final balance = prov.balance;

    // --- LOGIC FOR MONTHLY RESET ---
    final now = DateTime.now();
    final currentMonthExpenses = prov.expenses.where((e) {
      return e.date.month == now.month && e.date.year == now.year;
    }).toList();

    final sortedExpenses = List<Expense>.from(currentMonthExpenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    // ----------------------------------------

    final String currentMonthName = DateFormat('MMMM').format(now);

    return Stack(
      children: [
        // background image (faint)
        Positioned.fill(
          child: Opacity(
            opacity: 0.18,
            child: Image.asset(
              'assets/images/background_photo.png',
              fit: BoxFit.cover,
              repeat: ImageRepeat.repeat,
              alignment: Alignment.topCenter,
            ),
          ),
        ),

        // main content
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Column(
              children: [
                // BALANCE CARD
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _showSetBalanceDialog(context, balance),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            jungleGreen.withOpacity(0.95),
                            jungleGreen.withOpacity(0.82)
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: jungleGreen.withOpacity(0.12),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          )
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.account_balance_wallet,
                              size: 22,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Total Balance',
                                    style: _label.copyWith(color: Colors.white70, fontSize: 12)),
                                const SizedBox(height: 6),
                                Text(
                                  _currency.format(balance),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'Tap to edit total balance',
                                  style: _label.copyWith(color: Colors.white70, fontSize: 11),
                                ),
                              ],
                            ),
                          ),

                          // ⭐ বাটন সেকশন: হিস্ট্রি এবং অ্যাড মানি
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // History Button (New)
                              IconButton(
                                onPressed: () => _showDepositHistory(context),
                                icon: const Icon(Icons.history, color: Colors.white),
                                tooltip: 'Add History',
                              ),
                              // Add Money Button
                              IconButton(
                                onPressed: () => _showAddMoneyDialog(context, balance),
                                icon: const Icon(Icons.add_circle_outline, color: Colors.white),
                                tooltip: 'Add Money',
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ADD EXPENSE BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () => _showAddExpenseSheet(context),
                    icon: const Icon(Icons.add, size: 18, color: Colors.white),
                    label: const Text(
                      "Add Expense",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: jungleGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Expenses header
                Row(
                  children: [
                    Text('Expenses ($currentMonthName)', style: _title),
                    const Spacer(),
                    if (sortedExpenses.isNotEmpty)
                      Text('${sortedExpenses.length}', style: _label),
                  ],
                ),

                const SizedBox(height: 10),

                // EXPENSE LIST
                Expanded(
                  child: sortedExpenses.isEmpty
                      ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.receipt_long, size: 48, color: deepTeal.withOpacity(0.5)),
                        const SizedBox(height: 10),
                        Text('No expenses for $currentMonthName', style: _label),
                      ],
                    ),
                  )
                      : ListView.separated(
                    padding: const EdgeInsets.only(bottom: 100),
                    itemCount: sortedExpenses.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (ctx, i) {
                      final e = sortedExpenses[i];
                      return Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _showEditExpense(context, e),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            child: Row(
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: paleBg,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.shopping_bag_outlined, color: jungleGreen),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        e.note.isEmpty ? e.category : e.note,
                                        style: _title.copyWith(fontSize: 14),
                                      ),
                                      const SizedBox(height: 4),
                                      if (e.note.isNotEmpty)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: paleBg,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(e.category, style: _subtitle.copyWith(color: royalNavy)),
                                        ),
                                      const SizedBox(height: 6),
                                      Text(DateFormat.yMMMd().format(e.date), style: _subtitle),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFE9E9),
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: Colors.red.withOpacity(0.1)),
                                      ),
                                      child: Text(
                                        '- ৳${e.amount.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          color: Color(0xFFDC3545),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    PopupMenuButton<String>(
                                      onSelected: (v) {
                                        if (v == 'edit') _showEditExpense(context, e);
                                        if (v == 'delete') {
                                          Provider.of<FinanceProvider>(context, listen: false)
                                              .deleteExpense(e.id);
                                        }
                                      },
                                      itemBuilder: (_) => const [
                                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                                        PopupMenuItem(value: 'delete', child: Text('Delete')),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────
  // MAIN SCAFFOLD WITH UPDATED FLOATING NAV
  // ───────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    // এখানে StatisticsScreen যোগ করা হয়েছে (যদি আপনার ফাইলে থাকে)
    final List<Widget> _widgetOptions = <Widget>[
      _buildHomeTab(context),
      const MonthlyExpensesScreen(),
      const StatisticsScreen(), // Stats Tab
      const LoansScreen(),
    ];

    return Scaffold(
      backgroundColor: paleBg,
      extendBody: true,

      appBar: _selectedIndex == 0
          ? AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: const IconThemeData(color: royalNavy),
        title: Text('My Wallet', style: _heading),
      )
          : null,

      body: Stack(
        children: [
          IndexedStack(
            index: _selectedIndex,
            children: _widgetOptions,
          ),

          // Positioned custom Nav at bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 24,
            child: SafeArea(
              top: false,
              child: Center(
                child: _ThreeDFloatingNav(
                  selectedIndex: _selectedIndex,
                  onTap: _onItemTapped,
                  animation: _animController,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────────────────────
// UPDATED: FLOATING CAPSULE NAVIGATION
// ───────────────────────────────────────────
class _ThreeDFloatingNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final AnimationController animation;

  const _ThreeDFloatingNav({
    Key? key,
    required this.selectedIndex,
    required this.onTap,
    required this.animation,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final double height = 72.0;
    final double width = MediaQuery.of(context).size.width * 0.92;

    final items = <_NavItemData>[
      _NavItemData(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
      _NavItemData(icon: Icons.calendar_today_outlined, activeIcon: Icons.calendar_month, label: 'Monthly'),
      _NavItemData(icon: Icons.pie_chart_outline, activeIcon: Icons.pie_chart, label: 'Stats'),
      _NavItemData(icon: Icons.people_outline, activeIcon: Icons.people, label: 'Loans'),
    ];

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          // Deep shadow for floating effect
          BoxShadow(
            color: const Color(0xFF2C3E50).withOpacity(0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: 2,
          ),
          // Subtle border for definition
          BoxShadow(
            color: Colors.white.withOpacity(0.5),
            blurRadius: 0,
            offset: const Offset(0, 0),
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(items.length, (i) {
          return _NavButton(
            data: items[i],
            isActive: i == selectedIndex,
            onTap: () => onTap(i),
          );
        }),
      ),
    );
  }
}

class _NavItemData {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  _NavItemData({required this.icon, required this.activeIcon, required this.label});
}

class _NavButton extends StatelessWidget {
  final _NavItemData data;
  final bool isActive;
  final VoidCallback onTap;

  const _NavButton({
    Key? key,
    required this.data,
    required this.isActive,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color activeColor = jungleGreen;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: EdgeInsets.symmetric(
            horizontal: isActive ? 16 : 10,
            vertical: 8
        ),
        decoration: BoxDecoration(
          color: isActive ? activeColor.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: isActive ? 1.1 : 1.0,
              duration: const Duration(milliseconds: 250),
              child: Icon(
                isActive ? data.activeIcon : data.icon,
                size: 24,
                color: isActive ? activeColor : Colors.grey.shade400,
              ),
            ),
            const SizedBox(height: 4),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                color: isActive ? activeColor : Colors.grey.shade400,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                fontSize: 10,
              ),
              child: Text(data.label),
            ),
          ],
        ),
      ),
    );
  }
}