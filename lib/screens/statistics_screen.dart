import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/finance_provider.dart';
import '../models/expense.dart'; // Expense মডেল ইমপোর্ট করা জরুরি
import '../theme.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({Key? key}) : super(key: key);

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  // ১. বর্তমান মাস দিয়ে শুরু হবে
  DateTime _selectedDate = DateTime.now();
  int _touchedIndex = -1;

  // মাস পরিবর্তন করার ফাংশন
  void _changeMonth(int months) {
    setState(() {
      _selectedDate = DateTime(
        _selectedDate.year,
        _selectedDate.month + months,
        _selectedDate.day,
      );
      // মাস পাল্টালে সিলেকশন রিসেট হবে
      _touchedIndex = -1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final prov = Provider.of<FinanceProvider>(context);
    final allExpenses = prov.expenses;
    final _currency = NumberFormat.currency(locale: 'en_US', symbol: '৳', decimalDigits: 0);

    // ২. শুধুমাত্র সিলেক্ট করা মাসের খরচ ফিল্টার করা
    final List<Expense> filteredExpenses = allExpenses.where((e) {
      return e.date.month == _selectedDate.month && e.date.year == _selectedDate.year;
    }).toList();

    // ৩. ক্যাটাগরি অনুযায়ী ক্যালকুলেশন (ফিল্টার করা ডেটা দিয়ে)
    final Map<String, double> categoryTotals = {};
    double totalExpense = 0.0;

    for (var e in filteredExpenses) {
      totalExpense += e.amount;
      if (categoryTotals.containsKey(e.category)) {
        categoryTotals[e.category] = categoryTotals[e.category]! + e.amount;
      } else {
        categoryTotals[e.category] = e.amount;
      }
    }

    final sortedEntries = categoryTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final List<Color> chartColors = [
      jungleGreen,
      deepTeal,
      antiqueGold,
      royalNavy,
      const Color(0xFFE76F51),
      const Color(0xFF2A9D8F),
    ];

    // সেন্টারের টেক্সট লজিক
    String centerLabel = 'Total';
    String centerAmount = _currency.format(totalExpense);

    if (_touchedIndex != -1 && _touchedIndex < sortedEntries.length) {
      centerLabel = sortedEntries[_touchedIndex].key;
      centerAmount = _currency.format(sortedEntries[_touchedIndex].value);
    }

    return Scaffold(
      backgroundColor: paleBg,
      appBar: AppBar(
        title: Text('Statistics', style: appTextTheme.displayMedium),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: royalNavy),
      ),
      body: Stack(
        children: [
          // Background Image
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

          Column(
            children: [
              // ──────────────────────────────────────────────
              // 4. MONTH SELECTOR HEADER (নতুন যোগ করা হয়েছে)
              // ──────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                color: Colors.transparent,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: royalNavy),
                      onPressed: () => _changeMonth(-1), // আগের মাস
                    ),
                    const SizedBox(width: 16),
                    Text(
                      DateFormat('MMMM yyyy').format(_selectedDate), // যেমন: December 2025
                      style: appTextTheme.titleLarge?.copyWith(fontSize: 20),
                    ),
                    const SizedBox(width: 16),
                    IconButton(
                      icon: const Icon(Icons.arrow_forward_ios, size: 20, color: royalNavy),
                      onPressed: () {
                        // চাইলে এখানে ফিউচার ডেট ব্লক করতে পারেন
                        _changeMonth(1); // পরের মাস
                      },
                    ),
                  ],
                ),
              ),

              // ──────────────────────────────────────────────
              // 5. MAIN CONTENT (SCROLLABLE)
              // ──────────────────────────────────────────────
              Expanded(
                child: filteredExpenses.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.pie_chart_outline, size: 60, color: Colors.grey.withOpacity(0.3)),
                      const SizedBox(height: 10),
                      Text(
                        'No expenses in\n${DateFormat('MMMM').format(_selectedDate)}',
                        textAlign: TextAlign.center,
                        style: appTextTheme.bodyMedium?.copyWith(color: Colors.grey),
                      ),
                    ],
                  ),
                )
                    : SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 100),
                  child: Column(
                    children: [
                      const SizedBox(height: 10),
                      Text('Expense Breakdown', style: appTextTheme.titleMedium),
                      const SizedBox(height: 20),

                      // --- CHART ---
                      Center(
                        child: SizedBox(
                          height: 250,
                          width: 250,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              GestureDetector(
                                onTapUp: (details) {
                                  final RenderBox box = context.findRenderObject() as RenderBox;
                                  final Offset localOffset = details.localPosition;
                                  final double width = 250;
                                  final double height = 250;
                                  final Offset center = Offset(width / 2, height / 2);
                                  final double dx = localOffset.dx - center.dx;
                                  final double dy = localOffset.dy - center.dy;
                                  final double touchRadius = sqrt(dx * dx + dy * dy);

                                  if (touchRadius > (width / 2)) {
                                    setState(() => _touchedIndex = -1);
                                    return;
                                  }

                                  double touchAngle = atan2(dy, dx);
                                  double startAngle = -pi / 2;
                                  double relativeAngle = touchAngle - startAngle;
                                  if (relativeAngle < 0) relativeAngle += 2 * pi;

                                  double currentStart = 0.0;
                                  int newIndex = -1;

                                  for (int i = 0; i < sortedEntries.length; i++) {
                                    final double sweep = (sortedEntries[i].value / totalExpense) * 2 * pi;
                                    if (relativeAngle >= currentStart && relativeAngle < (currentStart + sweep)) {
                                      newIndex = i;
                                      break;
                                    }
                                    currentStart += sweep;
                                  }

                                  setState(() {
                                    if (_touchedIndex == newIndex) {
                                      _touchedIndex = -1;
                                    } else {
                                      _touchedIndex = newIndex;
                                    }
                                  });
                                },
                                child: CustomPaint(
                                  size: const Size(250, 250),
                                  painter: PieChartPainter(
                                    categories: sortedEntries,
                                    total: totalExpense,
                                    colors: chartColors,
                                    touchedIndex: _touchedIndex,
                                  ),
                                ),
                              ),

                              // Center Text
                              IgnorePointer(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      centerLabel,
                                      style: appTextTheme.bodySmall?.copyWith(
                                        fontSize: 14,
                                        color: royalNavy.withOpacity(0.7),
                                      ),
                                      textAlign: TextAlign.center,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      centerAmount,
                                      style: appTextTheme.displaySmall?.copyWith(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: jungleGreen,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // --- LIST ---
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: List.generate(sortedEntries.length, (index) {
                            final entry = sortedEntries[index];
                            final percentage = (entry.value / totalExpense * 100);
                            final color = chartColors[index % chartColors.length];
                            final isSelected = _touchedIndex == index;

                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (_touchedIndex == index) {
                                    _touchedIndex = -1;
                                  } else {
                                    _touchedIndex = index;
                                  }
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.only(bottom: 10),
                                decoration: BoxDecoration(
                                  color: isSelected ? Colors.white : Colors.white.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(12),
                                  border: isSelected ? Border.all(color: jungleGreen, width: 2) : null,
                                  boxShadow: isSelected
                                      ? [BoxShadow(color: jungleGreen.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 4))]
                                      : [const BoxShadow(color: Colors.black12, blurRadius: 2, offset: Offset(0, 1))],
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: color,
                                    radius: 8,
                                  ),
                                  title: Text(entry.key, style: appTextTheme.titleMedium),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: LinearProgressIndicator(
                                      value: percentage / 100,
                                      backgroundColor: paleBg,
                                      color: color,
                                      minHeight: 6,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '৳ ${entry.value.toStringAsFixed(0)}',
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                      Text(
                                        '${percentage.toStringAsFixed(1)}%',
                                        style: appTextTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// --- CUSTOM PAINTER (আগের মতই আছে) ---
class PieChartPainter extends CustomPainter {
  final List<MapEntry<String, double>> categories;
  final double total;
  final List<Color> colors;
  final int touchedIndex;

  PieChartPainter({
    required this.categories,
    required this.total,
    required this.colors,
    this.touchedIndex = -1,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width / 2, size.height / 2);
    final double strokeWidth = 35;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    double startAngle = -pi / 2;

    for (int i = 0; i < categories.length; i++) {
      final sweepAngle = (categories[i].value / total) * 2 * pi;
      paint.color = colors[i % colors.length];

      if (i == touchedIndex) {
        paint.strokeWidth = 45;
      } else {
        paint.strokeWidth = 35;
      }

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 25),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant PieChartPainter oldDelegate) {
    return oldDelegate.touchedIndex != touchedIndex ||
        oldDelegate.total != total ||
        oldDelegate.categories != categories;
  }
}