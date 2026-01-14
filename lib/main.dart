import 'package:flutter/material.dart';
import 'screens/welcome_screen.dart';
import 'screens/team_screen.dart';
import 'screens/home_screen.dart';
import 'screens/category/category_screen.dart';
import 'screens/category/category_form_screen.dart';
import 'screens/transaction/transaction_screen.dart';
import 'screens/transaction/transaction_form_screen.dart';
import 'screens/report_screen.dart';
import 'screens/settings_screen.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Control Financiero Personal',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/welcome',
      routes: {
        '/welcome': (context) => const WelcomeScreen(),
        '/team': (context) => const TeamScreen(),
        '/home': (context) => const HomeScreen(),
        '/categorias': (context) => const CategoryScreen(),
        '/categorias/form': (context) => const CategoryFormScreen(),
        '/transacciones': (context) => const TransactionScreen(),
        '/transacciones/form': (context) => const TransactionFormScreen(),
        '/reportes': (context) => const ReportScreen(),
        '/ajustes': (context) => const SettingsScreen(),
      },
    );
  }
}
