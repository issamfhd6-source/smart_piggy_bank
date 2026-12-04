import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'providers/category_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/product_provider.dart'; // المحرك الجديد
import 'screens/dashboard_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CategoryProvider()..loadData()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()..loadSettings()),
        ChangeNotifierProvider(create: (_) => ProductProvider()..loadProducts()), // المنتجات
      ],
      child: const SmartPiggyBankApp(),
    ),
  );
}

class SmartPiggyBankApp extends StatelessWidget {
  const SmartPiggyBankApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Chad A. V. S',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121220),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00ADB5), brightness: Brightness.dark),
        textTheme: GoogleFonts.tajawalTextTheme(ThemeData.dark().textTheme),
        useMaterial3: true,
      ),
      home: const DashboardScreen(),
    );
  }
}
