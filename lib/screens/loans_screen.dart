// lib/screens/loans_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/finance_provider.dart';
import '../models/loan.dart';
import '../theme.dart';

class LoansScreen extends StatelessWidget {
  const LoansScreen({Key? key}) : super(key: key);

  void _showEditLoan(BuildContext context, Loan l) {
    final prov = Provider.of<FinanceProvider>(context, listen: false);
    final _person = TextEditingController(text: l.person);
    final _amount = TextEditingController(text: l.amount.toString());
    final _note = TextEditingController(text: l.note);
    DateTime _d = l.date;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(builder: (ctx, setInner) {
        return AlertDialog(
          title: Text('Edit Loan', style: appTextTheme.titleLarge),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              TextField(
                  controller: _person,
                  decoration: const InputDecoration(labelText: 'Person')),
              const SizedBox(height: 8),
              TextField(
                  controller: _amount,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Amount')),
              const SizedBox(height: 8),
              TextField(
                  controller: _note,
                  decoration: const InputDecoration(labelText: 'Note')),
              const SizedBox(height: 12),
              Row(children: [
                Text(DateFormat.yMMMd().format(_d),
                    style: appTextTheme.bodySmall),
                const Spacer(),
                TextButton(
                    onPressed: () async {
                      final d = await showDatePicker(
                          context: ctx,
                          initialDate: _d,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now());
                      if (d != null) setInner(() => _d = d);
                    },
                    child: const Text('Pick')),
              ]),
            ]),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
                onPressed: () {
                  final amt = double.tryParse(_amount.text) ?? l.amount;
                  prov.editLoan(l.id,
                      person: _person.text,
                      amount: amt,
                      date: _d,
                      note: _note.text);
                  Navigator.pop(ctx);
                },
                child: const Text('Save')),
          ],
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<FinanceProvider>(context);

    void _showAddLoan() {
      final _person = TextEditingController();
      final _amount = TextEditingController();
      DateTime _date = DateTime.now();
      final _note = TextEditingController();

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('Add Loan', style: appTextTheme.titleLarge),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                    controller: _person,
                    decoration: const InputDecoration(labelText: 'Person')),
                TextField(
                    controller: _amount,
                    keyboardType:
                    TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Amount')),
                TextField(
                    controller: _note,
                    decoration: const InputDecoration(labelText: 'Note')),
                Row(
                  children: [
                    Text('Date: ${DateFormat.yMMMd().format(_date)}',
                        style: appTextTheme.bodySmall),
                    const Spacer(),
                    TextButton(
                        onPressed: () async {
                          final d = await showDatePicker(
                              context: context,
                              initialDate: _date,
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now());
                          if (d != null) _date = d;
                        },
                        child: const Text('Pick')),
                  ],
                )
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel')),
            ElevatedButton(
                onPressed: () {
                  final a = double.tryParse(_amount.text) ?? 0.0;
                  if (_person.text.isEmpty || a <= 0) return;
                  prov.addLoan(_person.text, a, _date, note: _note.text);
                  Navigator.pop(context);
                },
                child: const Text('Save')),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: paleBg, // Updated

      appBar: AppBar(
        title: const Text('Loans'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: royalNavy), // Updated
        titleTextStyle: appTextTheme.displayMedium?.copyWith(fontSize: 20),

        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: TextButton.icon(
              onPressed: _showAddLoan,
              icon: const Icon(Icons.add_circle_outline,
                  color: jungleGreen, size: 20), // Updated
              label: const Text(
                'Add Loan',
                style: TextStyle(
                  color: jungleGreen, // Updated
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              style: TextButton.styleFrom(
                backgroundColor: paleBg.withOpacity(0.5), // Updated
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
        ],
      ),

      body: Stack(
        children: [
          // 1. Background Image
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

          // 2. Main Content
          prov.loans.isEmpty
              ? Center(
              child: Text('No loans recorded',
                  style: appTextTheme.bodyMedium))
              : ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
            itemCount: prov.loans.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final l = prov.loans[i];
              return Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 2,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  leading: CircleAvatar(
                    backgroundColor: paleBg, // Updated
                    child: Text(
                        l.person.isNotEmpty
                            ? l.person[0].toUpperCase()
                            : '?',
                        style: const TextStyle(color: jungleGreen)), // Updated
                  ),
                  title: Text(
                      '${l.person} — ৳ ${l.amount.toStringAsFixed(2)}',
                      style: appTextTheme.titleMedium),
                  subtitle: Text(
                      '${DateFormat.yMMMd().format(l.date)} • ${l.note}',
                      style: appTextTheme.bodySmall),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') _showEditLoan(context, l);
                      if (v == 'delete') prov.deleteLoan(l.id);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(
                          value: 'delete', child: Text('Delete')),
                    ],
                  ),
                  onTap: () => _showEditLoan(context, l),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}