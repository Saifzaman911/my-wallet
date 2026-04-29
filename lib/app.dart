import 'package:flutter/material.dart';
import '../screens/splash_screen.dart';
import '../screens/home_screen.dart';
import '../screens/loans_screen.dart';
import '../screens/monthly_expenses_screen.dart';
import '../screens/statistics_screen.dart'; // নতুন স্ক্রিন ইমপোর্ট
import '../theme.dart';

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Wallet',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      initialRoute: '/',
      routes: {
        '/': (_) => const SplashScreen(),
        '/home': (_) => const HomeScreen(),
        '/loans': (_) => const LoansScreen(),
        '/monthly_expenses': (_) => const MonthlyExpensesScreen(),
        '/statistics': (_) => const StatisticsScreen(), // নতুন রাউট
      },
    );
  }
}

void main() {
  runApp(const MyApp());
}