import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../models/transaction_model.dart';
import 'calculator_screen.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key, this.initialType = 'deposit'});
  final String initialType;

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  late String _type;
  String _priority = 'عادية';
  int? _selectedCatId;
  final _amountController = TextEditingController();
  final _qtyController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
  }

  void _save() async {
    if (_selectedCatId == null || _amountController.text.isEmpty) return;
    final provider = Provider.of<CategoryProvider>(context, listen: false);
    final cat = provider.categories.firstWhere((c) => c.id == _selectedCatId);

    final tx = TransactionModel(
      categoryId: _selectedCatId!, type: _type,
      amount: double.tryParse(_amountController.text) ?? 0,
      quantity: double.tryParse(_qtyController.text) ?? 0,
      currency: cat.currency, date: DateTime.now(),
      note: _noteController.text, priority: _priority,
    );

    await provider.addTransaction(tx);
    if (mounted) Navigator.pop(context);
  }

  void _openCalculator() async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const CalculatorScreen()));
    if (result != null && result > 0) {
      setState(() => _amountController.text = result.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = Provider.of<CategoryProvider>(context).categories;
    
    return Scaffold(
      appBar: AppBar(title: const Text('عملية جديدة')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            DropdownButtonFormField<String>(
              value: _type,
              items: const [
                DropdownMenuItem(value: 'deposit', child: Text('إيداع / مبيعات')),
                DropdownMenuItem(value: 'withdraw', child: Text('سحب / مصروفات')),
              ],
              onChanged: (v) => setState(() => _type = v!),
              decoration: const InputDecoration(labelText: 'نوع العملية'),
            ),
            if (_type == 'withdraw') ...[
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _priority,
                items: const [
                  DropdownMenuItem(value: 'ضروريات', child: Text('ضروريات')),
                  DropdownMenuItem(value: 'عادية', child: Text('عادية')),
                  DropdownMenuItem(value: 'كماليات', child: Text('كماليات')),
                ],
                onChanged: (v) => setState(() => _priority = v!),
                decoration: const InputDecoration(labelText: 'نوع المصروف'),
              ),
            ],
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              value: _selectedCatId,
              items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
              onChanged: (v) => setState(() => _selectedCatId = v),
              decoration: const InputDecoration(labelText: 'الصنف'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'المبلغ الإجمالي',
                suffixIcon: IconButton(icon: const Icon(Icons.calculate, color: Colors.cyan), onPressed: _openCalculator),
              ),
            ),
            const SizedBox(height: 10),
            if (_type == 'deposit')
              TextField(
                controller: _qtyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'الكمية المباعة'),
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(backgroundColor: _type == 'deposit' ? Colors.green : Colors.red),
              child: Text(_type == 'deposit' ? 'تأكيد الإيداع' : 'تأكيد السحب'),
            ),
          ],
        ),
      ),
    );
  }
}
