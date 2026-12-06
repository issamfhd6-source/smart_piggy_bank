import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/category_provider.dart';
import '../models/debt_model.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';

class DebtsScreen extends StatelessWidget {
  const DebtsScreen({super.key});

  void _showAddDebtDialog(BuildContext context, CategoryProvider provider) {
    String personName = '';
    double amount = 0;
    String type = 'لي'; // عندي سلفة
    int categoryId = -2; // إيراد مباشر
    String note = '';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) {
          List<CategoryModel> cats = List.from(provider.categories);
          cats.add(CategoryModel(id: -2, name: 'الحصالة العامة (إيراد مباشر)', currency: 'ل.س جديدة', profitType: 'unit', profitValue: 0));
          
          return AlertDialog(
            backgroundColor: const Color(0xFF2A2A3C),
            title: const Text('إضافة دين / سلفة', style: TextStyle(color: Colors.cyanAccent)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(decoration: const InputDecoration(labelText: 'اسم الشخص'), onChanged: (v) => personName = v),
                  const SizedBox(height: 10),
                  TextField(decoration: const InputDecoration(labelText: 'المبلغ'), keyboardType: TextInputType.number, onChanged: (v) => amount = double.tryParse(v) ?? 0),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: type,
                    decoration: const InputDecoration(labelText: 'نوع الدين'),
                    items: const [
                      DropdownMenuItem(value: 'لي', child: Text('عندي سلفة (لي)')),
                      DropdownMenuItem(value: 'عليي', child: Text('أنا مدين (عليي)')),
                    ],
                    onChanged: (v) => setState(() => type = v!),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<int>(
                    value: categoryId,
                    decoration: const InputDecoration(labelText: 'يرتبط بصنف؟ (للتوفير)'),
                    items: cats.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                    onChanged: (v) => setState(() => categoryId = v!),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
              ElevatedButton(
                onPressed: () async {
                  if (personName.isEmpty || amount <= 0) return;
                  
                  final debt = DebtModel(personName: personName, amount: amount, type: type, categoryId: categoryId, date: DateTime.now());
                  await provider.addDebt(debt);

                  // إنشاء الحركة المالية المرتبطة بالدين
                  // إذا كان "لي" (عندي سلفة) يعني طلع فلوس من الحصالة (withdraw)
                  // إذا كان "عليي" (أنا مدين) يعني دخلت فلوس للحصالة (deposit)
                  final txType = type == 'لي' ? 'withdraw' : 'deposit';
                  final cat = provider.categories.firstWhere((c) => c.id == categoryId, orElse: () => CategoryModel(id: -2, name: 'الحصالة العامة', currency: 'ل.س جديدة', profitType: 'unit', profitValue: 0));
                  
                  final tx = TransactionModel(
                    categoryId: categoryId, type: txType, amount: amount, paidAmount: amount,
                    currency: cat.currency, date: DateTime.now(), note: 'دين: $type - $personName',
                  );
                  await provider.addTransaction(tx);

                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('حفظ'),
              ),
            ],
          );
        }
      ),
    );
  }

  void _showPayDialog(BuildContext context, CategoryProvider provider, DebtModel debt) {
    final payController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3C),
        title: Text('تسديد دفعة لـ ${debt.personName}'),
        content: TextField(decoration: const InputDecoration(labelText: 'المبلغ المدفوع'), keyboardType: TextInputType.number, controller: payController),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              double payAmount = double.tryParse(payController.text) ?? 0;
              if (payAmount <= 0) return;

              final updatedDebt = DebtModel(
                id: debt.id, personName: debt.personName, amount: debt.amount, 
                paidAmount: debt.paidAmount + payAmount, type: debt.type, 
                categoryId: debt.categoryId, date: debt.date
              );
              await provider.updateDebt(updatedDebt);

              // الحركة المالية للتسديد
              // إذا كان "لي" (بدو يرجعلي) يعني دخلت فلوس (deposit)
              // إذا كان "عليي" (أنا بدي دفع) يعني طلعت فلوس (withdraw)
              final txType = debt.type == 'لي' ? 'deposit' : 'withdraw';
              final cat = provider.categories.firstWhere((c) => c.id == debt.categoryId, orElse: () => CategoryModel(id: -2, name: 'الحصالة العامة', currency: 'ل.س جديدة', profitType: 'unit', profitValue: 0));
              
              final tx = TransactionModel(
                categoryId: debt.categoryId, type: txType, amount: payAmount, paidAmount: payAmount,
                currency: cat.currency, date: DateTime.now(), note: 'تسديد دفعة - ${debt.personName}',
              );
              await provider.addTransaction(tx);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('سجل الديون')),
      body: Consumer<CategoryProvider>(
        builder: (context, provider, child) {
          if (provider.debts.isEmpty) return const Center(child: Text('لا توجد ديون مسجلة'));
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: provider.debts.length,
            itemBuilder: (ctx, i) {
              final d = provider.debts[i];
              final remaining = d.amount - d.paidAmount;
              final isLana = d.type == 'لي';
              return Card(
                color: const Color(0xFF2A2A3C),
                child: ListTile(
                  leading: CircleAvatar(backgroundColor: isLana ? Colors.green : Colors.red, child: Icon(isLana ? Icons.arrow_downward : Icons.arrow_upward)),
                  title: Text(d.personName, style: GoogleFonts.tajawal(fontWeight: FontWeight.bold)),
                  subtitle: Text('${d.type} | المتبقي: ${remaining.toStringAsFixed(2)}', style: GoogleFonts.tajawal()),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (remaining > 0) IconButton(icon: const Icon(Icons.payment, color: Colors.cyanAccent), onPressed: () => _showPayDialog(context, provider, d)),
                      IconButton(icon: const Icon(Icons.delete, color: Colors.red), onPressed: () => provider.deleteDebt(d.id!)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.orange,
        icon: const Icon(Icons.add),
        label: const Text('دين جديد'),
        onPressed: () => _showAddDebtDialog(context, Provider.of<CategoryProvider>(context, listen: false)),
      ),
    );
  }
}
