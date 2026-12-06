import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // مهم عشان الخروج
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/category_provider.dart';
import 'transaction_screen.dart';
import 'add_category_screen.dart';
import 'settings_screen.dart';
import 'transaction_log_screen.dart';
import 'calculator_screen.dart';
import 'debts_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  // نافذة تأكيد الخروج
  Future<bool> _showExitDialog(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3C),
        title: const Text('تأكيد الخروج', style: TextStyle(color: Colors.cyanAccent)),
        content: const Text('هل أنت متأكد من رغبتك في الخروج من التطبيق؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false), // إلغاء
            child: const Text('إلغاء', style: TextStyle(color: Colors.white)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true), // خروج
            child: const Text('خروج', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // نمنع الخروج المباشر
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final shouldExit = await _showExitDialog(context);
        if (shouldExit) {
          SystemNavigator.pop(); // كود إغلاق التطبيق نهائياً
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('حصالتي الذكية'),
          centerTitle: true,
          backgroundColor: Colors.transparent,
          elevation: 0,
          actions: [
            IconButton(icon: const Icon(Icons.calculate, color: Colors.purpleAccent), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CalculatorScreen()))),
            IconButton(icon: const Icon(Icons.settings), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
          ],
        ),
        extendBodyBehindAppBar: true,
        drawer: Drawer(
          backgroundColor: const Color(0xFF1E1E2C),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const DrawerHeader(
                decoration: BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF00ADB5), Color(0xFF005F73)])),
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
              ListTile(leading: const Icon(Icons.handshake, color: Colors.orange), title: const Text('سجل الديون'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const DebtsScreen())); }),
              ListTile(leading: const Icon(Icons.list, color: Colors.purple), title: const Text('سجل العمليات'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionLogScreen())); }),
              const Divider(color: Colors.white24),
              ListTile(leading: const Icon(Icons.add_box, color: Colors.orange), title: const Text('إضافة صنف جديد'), onTap: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => const AddCategoryScreen())); }),
            ],
          ),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter, end: Alignment.bottomCenter,
              colors: [Color(0xFF121220), Color(0xFF1E1E2C)],
            )
          ),
          child: Consumer<CategoryProvider>(
            builder: (context, provider, child) {
              final piggy = provider.getGeneralPiggyBank();
              final availableSavings = provider.getAvailableSavings();
              
              return SafeArea(
                child: Column(
                  children: [
                    // الحصالة المودرن
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF00ADB5), Color(0xFF005F73)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [BoxShadow(color: Colors.cyan.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 10))],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Icon(Icons.savings, color: Colors.white, size: 45),
                              Text('الحصالة العامة', style: GoogleFonts.tajawal(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                            ],
                          ),
                          const SizedBox(height: 20),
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
                    
                    // كرت التوفير المودرن
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFB8860B)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [BoxShadow(color: Colors.amber.withOpacity(0.4), blurRadius: 15, offset: const Offset(0, 8))],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.security, color: Colors.white, size: 35),
                              const SizedBox(width: 15),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('صندوق التوفير', style: GoogleFonts.tajawal(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                                  Text('${availableSavings.toStringAsFixed(2)} ل.س', style: GoogleFonts.tajawal(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
                                ],
                              ),
                            ],
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.amber.shade800, shape: const StadiumBorder()),
                            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionScreen(initialType: 'withdraw', initialCategoryId: -1))),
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
                              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 100, top: 10),
                              itemCount: provider.categories.length,
                              itemBuilder: (context, index) {
                                final cat = provider.categories[index];
                                final profit = provider.getCategoryBalance(cat.id!);
                                final savings = provider.calculateCategorySavings(cat);

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 15),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF2A2A3C),
                                    borderRadius: BorderRadius.circular(20),
                                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.all(16),
                                    title: Text(cat.name, style: GoogleFonts.tajawal(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const SizedBox(height: 8),
                                        Text('الرصيد المتاح: ${profit.toStringAsFixed(2)} ${cat.currency}', style: GoogleFonts.tajawal(fontSize: 16, color: Colors.white)),
                                        Text('التوفير (20%): ${savings.toStringAsFixed(2)}', style: GoogleFonts.tajawal(fontSize: 14, color: Colors.greenAccent)),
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
                ),
              );
            },
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'add_tx',
          backgroundColor: const Color(0xFF00ADB5),
          onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionScreen())),
          icon: const Icon(Icons.swap_horiz, color: Colors.white),
          label: const Text('عملية جديدة', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  Widget _buildMoneyCol(String label, String amount) {
    return Column(
      children: [
        Text(label, style: GoogleFonts.tajawal(fontSize: 14, color: Colors.white70)),
        Text(amount, style: GoogleFonts.tajawal(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
      ],
    );
  }
}
