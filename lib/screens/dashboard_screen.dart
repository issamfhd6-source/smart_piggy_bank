import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/category_provider.dart';
import '../widgets/dashboard/piggy_bank_card.dart';
import '../widgets/dashboard/savings_card.dart';
import '../widgets/dashboard/category_list_card.dart';
import 'transaction_screen.dart';
import 'add_category_screen.dart';
import 'settings_screen.dart';
import 'transaction_log_screen.dart';
import 'debts_screen.dart';
import 'calculator_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<bool> _showExitDialog(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3C),
        title: const Text('تأكيد الخروج', style: TextStyle(color: Colors.cyanAccent)),
        content: const Text('هل أنت متأكد من رغبتك في الخروج من التطبيق؟'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('إلغاء', style: TextStyle(color: Colors.white))),
          TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('خروج', style: TextStyle(color: Colors.red))),
        ],
      ),
    ) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async {
        if (didPop) return;
        final shouldExit = await _showExitDialog(context);
        if (shouldExit) SystemNavigator.pop();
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
        drawer: _buildDrawer(context),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF121220), Color(0xFF1E1E2C)]),
          ),
          child: Consumer<CategoryProvider>(
            builder: (context, provider, child) {
              return SafeArea(
                child: Column(
                  children: [
                    PiggyBankCard(piggy: provider.getGeneralPiggyBank()),
                    SavingsCard(
                      availableSavings: provider.getAvailableSavings(),
                      onWithdraw: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransactionScreen(initialType: 'withdraw', initialCategoryId: -1))),
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: provider.categories.isEmpty
                          ? const Center(child: Text('لا توجد أصناف، أضف صنفاً جديداً للبدء'))
                          : ListView.builder(
                              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 100, top: 10),
                              itemCount: provider.categories.length,
                              itemBuilder: (context, index) {
                                final cat = provider.categories[index];
                                return CategoryListCard(
                                  category: cat,
                                  provider: provider,
                                  onEdit: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddCategoryScreen(categoryToEdit: cat))),
                                  onDelete: () => _confirmDelete(context, provider, cat.id!),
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

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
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
    );
  }

  void _confirmDelete(BuildContext context, CategoryProvider provider, int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف الصنف'),
        content: const Text('هل تريد حذف هذا الصنف وجميع عملياته؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          TextButton(onPressed: () { provider.deleteCategory(id); Navigator.pop(ctx); }, child: const Text('حذف', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}
