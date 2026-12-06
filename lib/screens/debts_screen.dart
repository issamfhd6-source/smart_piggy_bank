import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/category_provider.dart';
import '../models/debt_model.dart';
import '../models/debt_payment_model.dart';
import '../data/database_helper.dart'; // <--- هاد كان ناقص
class DebtsScreen extends StatelessWidget {
  const DebtsScreen({super.key});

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
              final isLana = d.type == 'لي';
              // ملاحظة: المتبقي بيتحسب جوّا شاشة التفاصيل، هون منعرض المبلغ الكلي لحين
              return Card(
                color: const Color(0xFF2A2A3C),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isLana ? Colors.green : Colors.red,
                    child: Icon(isLana ? Icons.arrow_downward : Icons.arrow_upward, color: Colors.white),
                  ),
                  title: Text(d.personName, style: GoogleFonts.tajawal(fontWeight: FontWeight.bold, fontSize: 18)),
                  subtitle: Text('${d.type} | ${d.totalAmount.toStringAsFixed(2)} ${d.currency}', style: GoogleFonts.tajawal()),
                  trailing: IconButton(
                    icon: const Icon(Icons.arrow_forward_ios, color: Colors.cyanAccent, size: 20),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DebtDetailsScreen(debt: d))),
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
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddDebtScreen())),
      ),
    );
  }
}
