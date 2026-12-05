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
    _selectedCatId = widget.initialCategoryId;
    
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
    final cat = provider.categories.firstWhere((c) => c.id == _selectedCatId, orElse: () => CategoryModel(id: -1, name: 'صندوق التوفير', currency: 'ل.س جديدة', profitType: 'unit', profitValue: 0));
    
    double requestedAmount = double.tryParse(_amountController.text) ?? 0;
    double availableInCat = provider.calculateCategoryProfit(cat);

    if (_type == 'withdraw' && requestedAmount > availableInCat && widget.transactionToEdit == null) {
      double shortfall = requestedAmount - availableInCat;
      _showShortfallDialog(provider, cat, shortfall, requestedAmount);
      return;
    }

    _executeSave(requestedAmount, overrideCatId: _selectedCatId);
  }

  void _showShortfallDialog(CategoryProvider provider, CategoryModel cat, double shortfall, double totalRequested) {
    int? secondCatId;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('الرصيد غير كافٍ'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('رصيد (${cat.name}) هو ${provider.calculateCategoryProfit(cat).toStringAsFixed(2)} فقط.\nينقصك: ${shortfall.toStringAsFixed(2)}.'),
              const SizedBox(height: 15),
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'اختر صنف آخر للسحب منه'),
                items: provider.categories.where((c) => c.id != cat.id && c.id != -1).map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                onChanged: (v) => secondCatId = v,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء', style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _executeSave(provider.calculateCategoryProfit(cat), overrideCatId: cat.id);
              if (secondCatId != null) _executeSave(shortfall, overrideCatId: secondCatId!);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('تأكيد السحب', style: TextStyle(color: Colors.cyanAccent)),
          ),
        ],
      ),
    );
  }

  void _executeSave(double amountToSave, {int? overrideCatId}) async {
    final provider = Provider.of<CategoryProvider>(context, listen: false);
    final catId = overrideCatId ?? _selectedCatId!;
    final cat = provider.categories.firstWhere((c) => c.id == catId, orElse: () => CategoryModel(id: -1, name: 'صندوق التوفير', currency: 'ل.س جديدة', profitType: 'unit', profitValue: 0));

    final tx = TransactionModel(
      id: overrideCatId == _selectedCatId ? widget.transactionToEdit?.id : null,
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

    if (overrideCatId == _selectedCatId && widget.transactionToEdit != null) {
      await provider.updateTransaction(tx);
    } else {
      await provider.addTransaction(tx);
    }
    if (mounted && overrideCatId == _selectedCatId) Navigator.pop(context);
  }

  void _openCalculator() async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => const CalculatorScreen()));
    if (result != null && result > 0) setState(() => _amountController.text = result.toString());
  }

  @override
  Widget build(BuildContext context) {
    List<CategoryModel> categories = List.from(Provider.of<CategoryProvider>(context).categories);
    if (!categories.any((c) => c.id == -1)) {
      categories.add(CategoryModel(id: -1, name: 'صندوق التوفير', currency: 'ل.س جديدة', profitType: 'unit', profitValue: 0));
    }

    final provider = Provider.of<CategoryProvider>(context);
    final selectedCat = _selectedCatId != null ? categories.firstWhere((c) => c.id == _selectedCatId, orElse: () => categories.first) : null;
    final available = selectedCat != null ? provider.calculateCategoryProfit(selectedCat) : 0.0;
    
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
            DropdownButtonFormField<int>(
              value: _selectedCatId,
              items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(), // <--- هنا التعديل
              onChanged: (v) => setState(() => _selectedCatId = v),
              decoration: InputDecoration(
                labelText: 'الصنف',
                helperText: selectedCat != null ? 'الرصيد المتاح: ${available.toStringAsFixed(2)} ${selectedCat.currency}' : null,
                helperStyle: const TextStyle(color: Colors.cyanAccent),
              ),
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
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _paymentStatus,
              items: const [
                DropdownMenuItem(value: 'نقدي', child: Text('نقدي')),
                DropdownMenuItem(value: 'آجل', child: Text('آجل')),
                DropdownMenuItem(value: 'جزئي', child: Text('جزئي')),
              ],
              onChanged: (v) => setState(() => _paymentStatus = v!),
              decoration: const InputDecoration(labelText: 'حالة الدفع'),
            ),
            if (_paymentStatus != 'نقدي') ...[
              const SizedBox(height: 10),
              TextField(controller: _personController, decoration: const InputDecoration(labelText: 'اسم الشخص')),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(backgroundColor: _type == 'deposit' ? Colors.green : Colors.red, padding: const EdgeInsets.all(15)),
              child: const Text('تأكيد وحفظ', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
