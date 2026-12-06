import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/category_provider.dart';
import '../models/debt_model.dart';

class AddDebtScreen extends StatefulWidget {
  const AddDebtScreen({super.key});

  @override
  State<AddDebtScreen> createState() => _AddDebtScreenState();
}

class _AddDebtScreenState extends State<AddDebtScreen> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  String _type = 'عليي'; // عليي (أنا مدين) أو لي (بدو يعطيني)
  String _currency = 'ل.س جديدة';

  void _save() async {
    if (_nameController.text.isEmpty || _amountController.text.isEmpty) return;
    final provider = Provider.of<CategoryProvider>(context, listen: false);

    final debt = DebtModel(
      personName: _nameController.text,
      totalAmount: double.tryParse(_amountController.text) ?? 0,
      type: _type,
      currency: _currency,
      date: DateTime.now(),
      notes: _noteController.text,
    );

    await provider.addDebt(debt);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('إضافة دين / سلفة')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'اسم الشخص', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'المبلغ الإجمالي', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(labelText: 'نوع الدين', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'عليي', child: Text('عليي (أنا مدين له)')),
                DropdownMenuItem(value: 'لي', child: Text('لي (هو مدين لي)')),
              ],
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              value: _currency,
              decoration: const InputDecoration(labelText: 'العملة', border: OutlineInputBorder()),
              items: ['ل.س جديدة', 'ل.س قديمة', 'دولار'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _currency = v!),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'ملاحظات (اختياري)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, padding: const EdgeInsets.all(15)),
              child: const Text('حفظ الدين', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
