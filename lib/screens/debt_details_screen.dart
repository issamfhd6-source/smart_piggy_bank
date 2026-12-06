import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../providers/category_provider.dart';
import '../models/debt_model.dart';
import '../models/debt_payment_model.dart';
import '../data/database_helper.dart';

class DebtDetailsScreen extends StatefulWidget {
  final DebtModel debt;
  const DebtDetailsScreen({super.key, required this.debt});

  @override
  State<DebtDetailsScreen> createState() => _DebtDetailsScreenState();
}

class _DebtDetailsScreenState extends State<DebtDetailsScreen> {
  List<DebtPaymentModel> _payments = [];
  double _totalPaid = 0;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  void _loadPayments() async {
    final payments = await DatabaseHelper().getDebtPayments(widget.debt.id!);
    setState(() {
      _payments = payments;
      _totalPaid = payments.fold(0, (sum, item) => sum + item.amount);
    });
  }

  void _addPayment() {
    final remaining = widget.debt.totalAmount - _totalPaid;
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF2A2A3C),
        title: const Text('تسديد دفعة', style: TextStyle(color: Colors.cyanAccent)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('المبلغ المتبقي: ${remaining.toStringAsFixed(2)} ${widget.debt.currency}', style: const TextStyle(color: Colors.white)),
            const SizedBox(height: 10),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'مبلغ الدفعة'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              double amount = double.tryParse(controller.text) ?? 0;
              if (amount <= 0) return;
              
              // 🛑 منع الدفع الزائد (منع السالب)
              if (amount > remaining) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('المبلغ أكبر من المتبقي!'), backgroundColor: Colors.red));
                return;
              }

              final payment = DebtPaymentModel(debtId: widget.debt.id!, amount: amount, date: DateTime.now());
              
              // حفظ الدفعة وتحديث المحرك عشان الحصالة تتحدث فوراً
              await Provider.of<CategoryProvider>(context, listen: false).addDebtPayment(payment);
              
              if (ctx.mounted) Navigator.pop(ctx);
              _loadPayments(); 
            },
            child: const Text('تأكيد الدفع'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.debt.totalAmount - _totalPaid;

    return Scaffold(
      appBar: AppBar(title: Text(widget.debt.personName)),
      body: Column(
        children: [
          // كرت الملخص
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A3C),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: Colors.cyanAccent.withOpacity(0.5)),
            ),
            child: Column(
              children: [
                Text('الدين الكلي: ${widget.debt.totalAmount.toStringAsFixed(2)} ${widget.debt.currency}', style: GoogleFonts.tajawal(fontSize: 16, color: Colors.white)),
                const SizedBox(height: 5),
                Text('المدفوع: ${_totalPaid.toStringAsFixed(2)}', style: GoogleFonts.tajawal(fontSize: 16, color: Colors.greenAccent)),
                const Divider(color: Colors.grey, height: 20),
                Text('المتبقي: ${remaining.toStringAsFixed(2)}', style: GoogleFonts.tajawal(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.redAccent)),
              ],
            ),
          ),
          
          // زر إضافة دفعة (بيظهر بس إذا في مبلغ متبقي)
          if (remaining > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ElevatedButton.icon(
                onPressed: _addPayment,
                icon: const Icon(Icons.payment),
                label: const Text('إضافة دفعة (قسط)'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(double.infinity, 50)),
              ),
            ),
            
          const SizedBox(height: 20),
          const Text('سجل الدفعات', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.cyanAccent)),
          
          // قائمة الدفعات
          Expanded(
            child: _payments.isEmpty
                ? const Center(child: Text('لا توجد دفعات مسجلة'))
                : ListView.builder(
                    itemCount: _payments.length,
                    itemBuilder: (ctx, i) {
                      final p = _payments[i];
                      return ListTile(
                        leading: const Icon(Icons.check_circle, color: Colors.green),
                        title: Text('دفعة: ${p.amount.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white)),
                        subtitle: Text(DateFormat('yyyy-MM-dd | hh:mm a').format(p.date), style: const TextStyle(color: Colors.grey)),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
