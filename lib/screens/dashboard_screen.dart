import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/category_provider.dart';
import 'transaction_screen.dart';
import 'add_category_screen.dart';
import 'settings_screen.dart';
import 'transaction_log_screen.dart';
import 'calculator_screen.dart';
import 'pos_screen.dart';
import 'products_screen.dart';)
  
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
          final totalSavings = provider.getTotalSavings();
          
          return Column(
            children: [
              // الحصالة العصرية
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
                    const Divider(color: Colors.white54, height: 30),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.security, color: Colors.amberAccent, size: 20),
                        const SizedBox(width: 8),
                        Text('إجمالي التوفير: ${totalSavings.toStringAsFixed(2)}', style: GoogleFonts.tajawal(fontSize: 16, color: Colors.amberAccent, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
              
              // أزرار المصاريف كـ Tabs
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildTabBtn(context, 'ضروريات', Colors.redAccent),
                  _buildTabBtn(context, 'عادية', Colors.orangeAccent),
                  _buildTabBtn(context, 'كماليات', Colors.blueAccent),
                ],
              ),
              const SizedBox(height: 10),

              // قائمة الأصناف (ضفنا Padding سفلي عشان ما تنحجب بالأزرار)
              Expanded(
                child: provider.categories.isEmpty
                    ? const Center(child: Text('لا توجد أصناف، أضف صنفاً جديداً للبدء'))
                    : ListView.builder(
                        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 100), // مساحة تحت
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
      // الأزرار العائمة (مرتبة عاليمين)
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          FloatingActionButton.extended(heroTag: 'pos', backgroundColor: Colors.green, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PosScreen())), icon: const Icon(Icons.point_of_sale, color: Colors.white), label: const Text('فاتورة', style: TextStyle(color: Colors.white))),
const SizedBox(height: 10),
FloatingActionButton.extended(heroTag: 'prods', backgroundColor: Colors.blueAccent, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProductsScreen())), icon: const Icon(Icons.inventory, color: Colors.white), label: const Text('منتجات', style: TextStyle(color: Colors.white))),
const SizedBox(height: 10),
// (الأزرار القديمة تنزل تحتها)
          FloatingActionButton.small(heroTag: 'calc', backgroundColor: Colors.purpleAccent, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CalculatorScreen())), child: const Icon(Icons.calculate, color: Colors.white)),
          const SizedBox(height: 10),
          FloatingActionButton.small(heroTag: 'log', backgroundColor: Colors.purple, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionLogScreen())), child: const Icon(Icons.list, color: Colors.white)),
          const SizedBox(height: 10),
          FloatingActionButton(heroTag: 'add_cat', backgroundColor: Colors.orange, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddCategoryScreen())), child: const Icon(Icons.add, color: Colors.white)),
          const SizedBox(height: 10),
          FloatingActionButton.extended(heroTag: 'add_tx', backgroundColor: const Color(0xFF00ADB5), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionScreen())), icon: const Icon(Icons.swap_horiz, color: Colors.white), label: const Text('عملية', style: TextStyle(color: Colors.white))),
        ],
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

  Widget _buildTabBtn(BuildContext context, String priority, Color color) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(backgroundColor: color.withOpacity(0.2), foregroundColor: color, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionScreen(initialType: 'withdraw'))),
      child: Text(priority, style: GoogleFonts.tajawal(fontWeight: FontWeight.bold)),
    );
  }
}
