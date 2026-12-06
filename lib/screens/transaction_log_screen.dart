import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/category_provider.dart';
import 'transaction_screen.dart';
import '../models/transaction_model.dart';

class TransactionLogScreen extends StatelessWidget {
  const TransactionLogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('سجل العمليات المفصل'),
          bottom: const TabBar(
            isScrollable: true,
            indicatorColor: Colors.cyanAccent,
            labelColor: Colors.cyanAccent,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'الكل'),
              Tab(text: 'إيداعات'),
              Tab(text: 'مصروفات'),
              Tab(text: 'سحب التوفير'),
            ],
          ),
        ),
        body: Consumer<CategoryProvider>(
          builder: (context, provider, child) {
            return TabBarView(
              children: [
                _buildList(provider, provider.transactions),
                _buildList(provider, provider.transactions.where((t) => t.type == 'deposit').toList()),
                _buildList(provider, provider.transactions.where((t) => t.type == 'withdraw' && t.categoryId != -1).toList()),
                _buildList(provider, provider.transactions.where((t) => t.type == 'withdraw' && t.categoryId == -1).toList()),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildList(CategoryProvider provider, List<TransactionModel> txList) {
    if (txList.isEmpty) {
      return const Center(child: Text('لا توجد عمليات في هذا القسم', style: TextStyle(color: Colors.grey)));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: txList.length,
      itemBuilder: (context, index) {
        final tx = txList[index];
        final cat = provider.categories.firstWhere((c) => c.id == tx.categoryId, orElse: () => provider.categories.first);
        final isDeposit = tx.type == 'deposit';
        final isSavings = tx.categoryId == -1;

        return Card(
          color: const Color(0xFF2A2A3C),
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isDeposit ? Icons.arrow_downward : Icons.arrow_upward,
                          color: isDeposit ? Colors.green : Colors.red,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${tx.amount.toStringAsFixed(2)} ${tx.currency}',
                          style: GoogleFonts.tajawal(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isDeposit ? Colors.greenAccent : Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      isSavings ? 'صندوق التوفير' : cat.name,
                      style: GoogleFonts.tajawal(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.cyanAccent),
                    ),
                  ],
                ),
                const Divider(color: Colors.white24, height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat('yyyy-MM-dd | hh:mm a').format(tx.date),
                      style: GoogleFonts.tajawal(fontSize: 12, color: Colors.grey),
                    ),
                    if (!isDeposit && !isSavings)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: Colors.orange.withOpacity(0.2), borderRadius: BorderRadius.circular(5)),
                        child: Text(tx.priority, style: GoogleFonts.tajawal(fontSize: 12, color: Colors.orangeAccent)),
                      ),
                  ],
                ),
                if (tx.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text('السبب: ${tx.note}', style: GoogleFonts.tajawal(fontSize: 14, color: Colors.white70)),
                ],
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blueAccent, size: 20),
                      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionScreen(transactionToEdit: tx))),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.redAccent, size: 20),
                      onPressed: () => provider.deleteTransaction(tx.id!),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
