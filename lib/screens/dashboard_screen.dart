import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/category_provider.dart';
import 'transaction_screen.dart';
import 'add_category_screen.dart';
import 'settings_screen.dart';
import 'transaction_log_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('حصالتي الذكية'),
        centerTitle: true,
        backgroundColor: const Color(0xFF1E1E2C),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: Consumer<CategoryProvider>(
        builder: (context, provider, child) {
          final totals = provider.getTotalProfitsByCurrency();
          return Column(
            children: [
              // كروت الأرصدة الإجمالية
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildTotalCard('جديدة', totals['ل.س جديدة']!),
                    _buildTotalCard('قديمة', totals['ل.س قديمة']!),
                    _buildTotalCard('دولار', totals['دولار']!),
                  ],
                ),
              ),
              Expanded(
                child: provider.categories.isEmpty
                    ? const Center(child: Text('لا توجد أصناف، أضف صنفاً جديداً للبدء'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        itemCount: provider.categories.length,
                        itemBuilder: (context, index) {
                          final cat = provider.categories[index];
                          final profit = provider.calculateCategoryProfit(cat);
                          final savings = provider.calculateCategorySavings(cat);

                          return Card(
                            color: const Color(0xFF2A2A3C),
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(cat.name, style: GoogleFonts.tajawal(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                                  const Divider(color: Colors.grey),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text('الربح: ${profit.toStringAsFixed(2)} ${cat.currency}', style: GoogleFonts.tajawal(fontSize: 16)),
                                      Text('التوفير: ${savings.toStringAsFixed(2)}', style: GoogleFonts.tajawal(fontSize: 16, color: Colors.greenAccent)),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton.extended(
            heroTag: 'log',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionLogScreen())),
            icon: const Icon(Icons.list),
            label: const Text('السجل'),
            backgroundColor: Colors.purple,
          ),
          const SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: 'add_cat',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddCategoryScreen())),
            icon: const Icon(Icons.add),
            label: const Text('صنف'),
            backgroundColor: Colors.orange,
          ),
          const SizedBox(height: 10),
          FloatingActionButton.extended(
            heroTag: 'add_tx',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionScreen())),
            icon: const Icon(Icons.swap_horiz),
            label: const Text('عملية'),
            backgroundColor: const Color(0xFF00ADB5),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCard(String label, double amount) {
    return Card(
      color: const Color(0xFF1E1E2C),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Text(label, style: GoogleFonts.tajawal(color: Colors.grey, fontSize: 14)),
            Text(amount.toStringAsFixed(0), style: GoogleFonts.tajawal(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}
