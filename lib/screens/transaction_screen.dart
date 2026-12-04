import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../models/transaction_model.dart';
import 'calculator_screen.dart';

class TransactionScreen extends StatefulWidget {
  final TransactionModel? transactionToEdit;
  final String initialType;
  const TransactionScreen({super.key, this.transactionToEdit, this.initialType = 'deposit'});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  late String _type;
  String _priority = 'عادية';
  String _paymentStatus = 'نقدي';
  int? _selectedCatId;
  final _amountController = TextEditingController();
  final _paidController = TextEditingController();
  final _personController = TextEditingController();
  final _qtyController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    if (widget.transactionToEdit != null) {
      _type = widget.transactionToEdit!.type;
      _priority = widget.transactionToEdit!.priority;
      _paymentStatus = widget.transactionToEdit!.paymentStatus;
      _selectedCatId = widget.transactionToEdit!.categoryId;
      _amountController.text = widget.transactionToEdit!.amount.toString();
      _paidController.text = widget.transactionToEdit!.paidAmount.toString();
      _personController.text = widget.transactionToEdit!.personName;
      _qtyController.text = widget.transactionToEdit!.quantity.toString();
      _noteController.text = widget.transactionToEdit!.note;
    }
  }

  void _save() async {
    if (_selectedCatId == null || _amountController.text.isEmpty) return;
    final provider = Provider.of<CategoryProvider>(context, listen: false);
    final cat = provider.categories.firstWhere((c) => c.id == _selectedCatId);
    
    double requestedAmount = double.tryParse(_amountController.text) ?? 0;
    double availableInCat = provider.calculateCategoryProfit(cat);

    if (_type == 'withdraw' && requestedAmount > availableInCat && widget.transactionToEdit == null) {
      double shortfall = requestedAmount - availableInCat;
      _showShortfallDialog(provider, cat, shortfall, requestedAmount);
      return;
    }

    _executeSave(requestedAmount);
  }

  void _showShortfallDialog(CategoryProvider provider, cat, double shortfall, double totalRequested) {
    int? secondCatId;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('الرصيد غير كافٍ'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('رصيد (${cat.name}) هو ${provider.calculateCategoryProfit(cat).toStringAsFixed(2)}.\nينقصك: ${shortfall.toStringAsFixed(2)}.\nهل تريد سحب الناقص من صنف آخر؟'),
            const SizedBox(height: 10),
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(labelText: 'اختر الصنف الآخر'),
              items: provider.categories.where((c) => c.id != cat.id).map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
              onChanged: (v) => secondCatId = v,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // هنا نقوم بتنفيذ عمليتين: سحب كامل رصيد الصنف الأول، والباقي من الصنف الثاني
              _executeSave(provider.calculateCategoryProfit(cat), overrideCatId: cat.id);
              _executeSave(shortfall, overrideCatId: secondCatId!);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('تأكيد السحب من الصنفين', style: TextStyle(color: Colors.cyanAccent)),
          ),
        ],
      ),
    );
  }

  void _executeSave(double amountToSave, {int? overrideCatId}) async {
    final provider = Provider.of<CategoryProvider>(context, listen: false);
    final catId = overrideCatId ?? _selectedCatId!;
    final cat = provider.categories.firstWhere((c) => c.id == catId);

    final tx = TransactionModel(
      id: overrideCatId == null ? widget.transactionToEdit?.id : null,
      categoryId: catId, 
      type: _type,
      amount: amountToSave,
      paidAmount: _paymentStatus == 'نقدي' ? amountToSave : (double.tryParse(_paidController.text) ?? 0),
      quantity: double.tryParse(_qtyController.text) ?? 0,
      currency: cat.currency, 
      date: DateTime.now(),
      note: _noteController.text, 
      priority: _priority,
      personName: _personController.text,
      paymentStatus: _paymentStatus,
    );

    if (overrideCatId == null && widget.transactionToEdit != null) {
      await provider.updateTransaction(tx);
    } else {
      await provider.addTransaction(tx);
    }
    if (mounted && overrideCatId == null) Navigator.pop(context);
  }

  void _openCalculator() async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const CalculatorScreen()));
    if (result != null && result > 0) setState(() => _amountController.text = result.toString());
  }

  @override
  Widget build(BuildContext context) {
    final categories = Provider.of<CategoryProvider>(context).categories;
    
    return Scaffold(
      appBar: AppBar(title: Text(widget.transactionToEdit == null ? 'عملية جديدة' : 'تعديل العملية')),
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
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _paymentStatus,
              items: const [
                DropdownMenuItem(value: 'نقدي', child: Text('نقدي (مدفوع بالكامل)')),
                DropdownMenuItem(value: 'آجل', child: Text('آجل (غير مدفوع)')),
                DropdownMenuItem(value: 'جزئي', child: Text('جزئي (دفع جزء)')),
              ],
              onChanged: (v) => setState(() => _paymentStatus = v!),
              decoration: const InputDecoration(labelText: 'حالة الدفع'),
            ),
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
                suffixIcon: IconButton(icon: const Icon(Icons.calculate, color: Colors.cyanAccent), onPressed: _openCalculator),
              ),
            ),
            if (_paymentStatus == 'جزئي') ...[
              const SizedBox(height: 10),
              TextField(controller: _paidController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'المبلغ المدفوع نقداً')),
            ],
            if (_paymentStatus != 'نقدي') ...[
              const SizedBox(height: 10),
              TextField(controller: _personController, decoration: const InputDecoration(labelText: 'اسم الشخص (المدين/الدائن)')),
            ],
            const SizedBox(height: 10),
            if (_type == 'deposit')
              TextField(controller: _qtyController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'الكمية المباعة')),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(backgroundColor: _type == 'deposit' ? Colors.green : Colors.red, padding: const EdgeInsets.all(15)),
              child: Text(widget.transactionToEdit == null ? (_type == 'deposit' ? 'تأكيد الإيداع' : 'تأكيد السحب') : 'حفظ التعديلات', style: const TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
