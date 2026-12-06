import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import 'calculator_screen.dart';

class TransactionScreen extends StatefulWidget {
  final TransactionModel? transactionToEdit;
  final String initialType;
  final int? initialCategoryId;

  const TransactionScreen({super.key, this.transactionToEdit, this.initialType = 'deposit', this.initialCategoryId});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  late String _type;
  int? _selectedCatId;
  final _amountController = TextEditingController();
  final _qtyController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    _selectedCatId = widget.initialCategoryId;
    
    if (widget.transactionToEdit != null) {
      _type = widget.transactionToEdit!.type;
      _selectedCatId = widget.transactionToEdit!.categoryId;
      _amountController.text = widget.transactionToEdit!.amount.toString();
      _noteController.text = widget.transactionToEdit!.note;
    }
  }

  void _save() async {
    if (_amountController.text.isEmpty) return;
    final provider = Provider.of<CategoryProvider>(context, listen: false);
    
    double requestedAmount = double.tryParse(_amountController.text) ?? 0;
    if (requestedAmount <= 0) return; 

    // 🛑 فحص الحصالة العامة قبل السحب (مبلغ الحصالة - التوفير)
    if (_type == 'withdraw') {
      final piggy = provider.getGeneralPiggyBank();
      double availableCash = double.tryParse(piggy['ل.س جديدة']!) ?? 0;
      
      // ملاحظة: هاد فحص مبسط، لو بدنا نكون دقيقين لازم نحول العملات
      if (requestedAmount > availableCash) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('عفواً، لا يوجد سيولة كافية في الحصالة لهذه العملية!'), backgroundColor: Colors.red),
        );
        return;
      }
    }

    _executeSave(requestedAmount);
    if (mounted) Navigator.pop(context);
  }

  void _executeSave(double amount) async {
    final provider = Provider.of<CategoryProvider>(context, listen: false);
    String currency = 'ل.س جديدة';
    if (_selectedCatId != null && _selectedCatId != -2) {
      currency = provider.categories.firstWhere((c) => c.id == _selectedCatId).currency;
    }

    final tx = TransactionModel(
      id: widget.transactionToEdit?.id,
      categoryId: _selectedCatId ?? -2, 
      type: _type,
      amount: amount,
      quantity: double.tryParse(_qtyController.text) ?? 0,
      currency: currency, 
      date: DateTime.now(),
      note: _noteController.text, 
    );

    if (widget.transactionToEdit == null) {
      await provider.addTransaction(tx);
    } else {
      await provider.updateTransaction(tx);
    }
  }

  @override
  Widget build(BuildContext context) {
    List<CategoryModel> categories = List.from(Provider.of<CategoryProvider>(context).categories);
    
    return Scaffold(
      appBar: AppBar(title: Text(widget.transactionToEdit == null ? 'عملية جديدة' : 'تعديل')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(labelText: 'نوع العملية', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'deposit', child: Text('إيداع / إيراد')),
                DropdownMenuItem(value: 'withdraw', child: Text('سحب / مصروف')),
              ],
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<int>(
              value: _selectedCatId,
              decoration: const InputDecoration(labelText: 'الصنف / الجهة', border: OutlineInputBorder()),
              items: [
                const DropdownMenuItem(value: -2, child: Text('الحصالة العامة (بدون صنف)')),
                ...categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
              ],
              onChanged: (v) => setState(() => _selectedCatId = v),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'المبلغ', border: OutlineInputBorder()),
            ),
            if (_type == 'deposit')
              Padding(
                padding: const EdgeInsets.only(top: 15.0),
                child: TextField(
                  controller: _qtyController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'الكمية (لحساب ربح الوحدة)', border: OutlineInputBorder()),
                ),
              ),
            const SizedBox(height: 15),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'السبب / ملاحظات', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(backgroundColor: _type == 'deposit' ? Colors.green : Colors.red, padding: const EdgeInsets.all(15)),
              child: const Text('تأكيد', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
