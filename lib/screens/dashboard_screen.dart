import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/category_provider.dart';
import 'transaction_screen.dart';
import 'add_category_screen.dart';
import 'settings_screen.dart';
import 'transaction_log_screen.dart';
import 'calculator_screen.dart';
import 'products_screen.dart';
import 'pos_screen.dart';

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
          IconButton(icon: const Icon(Icons.calculate, color: Colors.purpleAccent), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CalculatorScreen()))),
          IconButton(icon: const Icon(Icons.settings), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
        ],
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF1E1E2C),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF00ADB5)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.savings, color: Colors.white, size: 50),
                  SizedBox(height: 10),
                  Text('حصالتي الذكية', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            ListTile(leading: const Icon(Icons.dashboard, color: Colors.cyan), title: const Text('الرئيسية'), onTap: () => Navigator.pop(context)),
            ListTile(leading: const Icon(Icons.point_of_sale, color: Colors.green), title: const Text('نقاط البيع (فاتورة)'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const PosScreen())); }),
            ListTile(leading: const Icon(Icons.inventory, color: Colors.blueAccent), title: const Text('المنتجات'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductsScreen())); }),
            ListTile(leading: const Icon(Icons.list, color: Colors.purple), title: const Text('سجل العمليات'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionLogScreen())); }),
            const Divider(color: Colors.white24),
            ListTile(leading: const Icon(Icons.add_box, color: Colors.orange), title: const Text('إضافة صنف جديد'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const AddCategoryScreen())); }),
            ListTile(leading: const Icon(Icons.settings, color: Colors.grey), title: const Text('الإعدادات'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())); }),
          ],
        ),
      ),
      body: Consumer<CategoryProvider>(
        builder: (context, provider, child) {
          final piggy = provider.getGeneralPiggyBank();
          final availableSavings = provider.getAvailableSavings();
          
          return Column(
            children: [
              // الحصالة العامة
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Color(0xFF00ADB5), Color(0xFF005F73)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.cyan.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Icon(Icons.savings, color: Colors.white, size: 40),
                        Text('الحصالة العامة', style: GoogleFonts.tajawal(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                      ],
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildMoneyCol('جديدة', piggy['ل.س جديدة']!),
                        _buildMoneyCol('قديمة', piggy['ل.س قديمة']!),
                        _buildMoneyCol('دولار', piggy['دولار']!),
                      ],
                    ),
                  ],
                ),
              ),
              
              // كرت صندوق التوفير
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF2A2A3C),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.amberAccent, width: 1.5),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.security, color: Colors.amberAccent, size: 30),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('صندوق التوفير', style: GoogleFonts.tajawal(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.amberAccent)),
                            Text('${availableSavings.toStringAsFixed(2)} ل.س جديدة', style: GoogleFonts.tajawal(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                          ],
                        ),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.amberAccent, foregroundColor: Colors.black),
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionScreen(initialType: 'withdraw', initialCategoryId: -1)));
                      },
                      child: const Text('سحب', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // قائمة الأصناف
              Expanded(
                child: provider.categories.isEmpty
                    ? const Center(child: Text('لا توجد أصناف، أضف صنفاً جديداً للبدء'))
                    : ListView.builder(
                        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 100),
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
                                  Text('الرصيد المتبقي: ${profit.toStringAsFixed(2)} ${cat.currency}', style: GoogleFonts.tajawal(fontSize: 15)),
                                  Text('التوفير (20%): ${savings.toStringAsFixed(2)}', style: GoogleFonts.tajawal(fontSize: 15, color: Colors.greenAccent)),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(icon: const Icon(Icons.edit, color: Colors.blueAccent), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddCategoryScreen(categoryToEdit: cat)))),
                                  IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent), onPressed: () {
                                    showDialog(context: context, builder: (ctx) => AlertDialog(
                                      title: const Text('حذف الصنف'),
                                      content: const Text('هل تريد حذف هذا الصنف وجميع عملياته؟'),
                                      actions: [
                                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
                                        TextButton(onPressed: () { provider.deleteCategory(cat.id!); Navigator.pop(ctx); }, child: const Text('حذف', style: TextStyle(color: Colors.red))),
                                      ],
                                    ));
                                  }),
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
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add_tx',
        backgroundColor: const Color(0xFF00ADB5),
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionScreen())),
        icon: const Icon(Icons.swap_horiz, color: Colors.white),
        label: const Text('عملية جديدة', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildMoneyCol(String label, String amount) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.tajawal(fontSize: 14, color: Colors.white70)),
        Text(amount, style: GoogleFonts.tajawal(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
      ],
    );
  }
}
