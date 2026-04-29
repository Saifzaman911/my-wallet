import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/finance_provider.dart';
import '../models/expense.dart';
import '../theme.dart';

class MonthlyExpensesScreen extends StatelessWidget {
  const MonthlyExpensesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<FinanceProvider>(context);
    final allExpenses = prov.expenses;

    // 1. Group expenses by "Month Year" (e.g., "November 2025")
    final Map<String, List<Expense>> grouped = {};

    for (var e in allExpenses) {
      final key = DateFormat('MMMM yyyy').format(e.date);
      if (!grouped.containsKey(key)) {
        grouped[key] = [];
      }
      grouped[key]!.add(e);
    }

    // 2. Sort keys so LATEST month is first (Newest -> Oldest)
    final sortedKeys = grouped.keys.toList()
      ..sort((a, b) {
        final dateA = DateFormat('MMMM yyyy').parse(a);
        final dateB = DateFormat('MMMM yyyy').parse(b);
        // ⭐ Changed to Descending: Current month shows first
        return dateB.compareTo(dateA);
      });

    return Scaffold(
      backgroundColor: paleBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: royalNavy),
        title: Text('Monthly History', style: appTextTheme.displayMedium),
      ),
      body: Stack(
        children: [
          // ──────────────────────────────────────────────
          // 1. BACKGROUND IMAGE
          // ──────────────────────────────────────────────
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

          // ──────────────────────────────────────────────
          // 2. MAIN CONTENT
          // ──────────────────────────────────────────────
          sortedKeys.isEmpty
              ? Center(child: Text("No history yet", style: appTextTheme.bodyMedium))
              : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedKeys.length,
            itemBuilder: (context, index) {
              final monthKey = sortedKeys[index];
              final List<Expense> monthExpenses = grouped[monthKey]!;

              // ⭐ Sort expenses inside the month by Date (1st -> 30th)
              monthExpenses.sort((a, b) => a.date.compareTo(b.date));

              // Calculate total for this month
              final totalAmount = monthExpenses.fold(0.0, (sum, item) => sum + item.amount);

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                color: Colors.white.withOpacity(0.95),
                child: ExpansionTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  backgroundColor: Colors.transparent,
                  collapsedBackgroundColor: Colors.transparent,
                  textColor: royalNavy,
                  iconColor: jungleGreen,

                  // Month Title and Total
                  title: Text(
                    monthKey,
                    style: appTextTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Total: ৳ ${totalAmount.toStringAsFixed(0)}',
                    style: TextStyle(color: deepTeal, fontWeight: FontWeight.w600),
                  ),

                  // The list of expenses for this month
                  children: monthExpenses.map((e) {
                    return ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: paleBg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.receipt_long, size: 18, color: jungleGreen),
                      ),
                      title: Text(e.note.isEmpty ? e.category : e.note, style: appTextTheme.bodyMedium),
                      subtitle: Text(DateFormat.MMMd().format(e.date), style: appTextTheme.bodySmall),
                      trailing: Text(
                        '- ৳${e.amount.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Color(0xFFDC3545),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}