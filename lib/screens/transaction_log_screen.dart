import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/category_provider.dart';
import 'transaction_screen.dart';

class TransactionLogScreen extends StatelessWidget {
  const TransactionLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('سجل العمليات')),
      body: Consumer<CategoryProvider>(
        builder: (context, provider, child) {
          if (provider.transactions.isEmpty) {
            return const Center(child: Text('لا توجد عمليات مسجلة'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: provider.transactions.length,
            itemBuilder: (context, index) {
              final tx = provider.transactions[index];
              final cat = provider.categories.firstWhere((c) => c.id == tx.categoryId, orElse: () => provider.categories.first);
              final isDeposit = tx.type == 'deposit';
              
              return Card(
                color: const Color(0xFF2A2A3C),
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: isDeposit ? Colors.green : Colors.red,
                    child: Icon(isDeposit ? Icons.arrow_downward : Icons.arrow_upward, color: Colors.white),
                  ),
                  title: Text('${cat.name} - ${tx.amount} ${tx.currency}', style: GoogleFonts.tajawal(fontWeight: FontWeight.bold)),
                  subtitle: Text('${DateFormat('yyyy-MM-dd HH:mm').format(tx.date)} | ${tx.priority}', style: GoogleFonts.tajawal()),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blueAccent),
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionScreen(transactionToEdit: tx)));
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          provider.deleteTransaction(tx.id!);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
