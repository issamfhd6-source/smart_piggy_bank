import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/category_provider.dart';
import 'transaction_screen.dart';
import 'add_category_screen.dart';
import 'settings_screen.dart';
import 'transaction_log_screen.dart';
import 'calculator_screen.dart';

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
          IconButton(icon: const Icon(Icons.settings), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
        ],
      ),
      body: Consumer<CategoryProvider>(
        builder: (context, provider, child) {
          final piggy = provider.getGeneralPiggyBank();
          return Column(
            children: [
              // كرت الحصالة العامة
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A3C),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.cyanAccent, width: 1.5),
                ),
                child: Column(
                  children: [
                    Text('الحصالة العامة', style: GoogleFonts.tajawal(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                    const Divider(color: Colors.grey),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildPiggyRow('جديدة', piggy['ل.س جديدة']!),
                        _buildPiggyRow('قديمة', piggy['ل.س قديمة']!),
                        _buildPiggyRow('دولار', piggy['دولار']!),
                      ],
                    ),
                  ],
                ),
              ),
              // أزرار المصاريف
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildExpenseBtn(context, 'ضروريات', Colors.red),
                    _buildExpenseBtn(context, 'عادية', Colors.orange),
                    _buildExpenseBtn(context, 'كماليات', Colors.blue),
                  ],
                ),
              ),
              Expanded(
                child: provider.categories.isEmpty
                    ? const Center(child: Text('لا توجد أصناف، أضف صنفاً جديداً للبدء'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(12),
                        itemCount: provider.categories.length,
                        itemBuilder: (context, index) {
                          final cat = provider.categories[index];
                          final profit = provider.calculateCategoryProfit(cat);
                          final savings = provider.calculateCategorySavings(cat);

                          return Card(
                            color: const Color(0xFF2A2A3C),
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(12),
                              title: Text(cat.name, style: GoogleFonts.tajawal(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 5),
                                  Text('الربح: ${profit.toStringAsFixed(2)} ${cat.currency}', style: GoogleFonts.tajawal(fontSize: 15)),
                                  Text('التوفير (20%): ${savings.toStringAsFixed(2)}', style: GoogleFonts.tajawal(fontSize: 15, color: Colors.greenAccent)),
                                ],
                              ),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.redAccent),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (ctx) => AlertDialog(
                                      title: const Text('حذف الصنف'),
                                      content: const Text('هل تريد حذف هذا الصنف وجميع عملياته؟'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                                        TextButton(onPressed: () { provider.deleteCategory(cat.id!); Navigator.pop(ctx); }, child: const Text('حذف', style: TextStyle(color: Colors.red))),
                                      ],
                                    ),
                                  );
                                },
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
          FloatingActionButton(
            heroTag: 'calc',
            backgroundColor: Colors.purpleAccent,
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CalculatorScreen())),
            child: const Icon(Icons.calculate),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'log',
            backgroundColor: Colors.purple,
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionLogScreen())),
            child: const Icon(Icons.list),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'add_cat',
            backgroundColor: Colors.orange,
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddCategoryScreen())),
            child: const Icon(Icons.add),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'add_tx',
            backgroundColor: const Color(0xFF00ADB5),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionScreen())),
            child: const Icon(Icons.swap_horiz),
          ),
        ],
      ),
    );
  }

  Widget _buildPiggyRow(String label, double amount) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.tajawal(fontSize: 14, color: Colors.grey)),
        Text(amount.toStringAsFixed(0), style: GoogleFonts.tajawal(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
      ],
    );
  }

  Widget _buildExpenseBtn(BuildContext context, String priority, Color color) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(backgroundColor: color.withOpacity(0.3), foregroundColor: Colors.white),
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionScreen(initialType: 'withdraw'))),
      child: Text(priority),
    );
  }
}
