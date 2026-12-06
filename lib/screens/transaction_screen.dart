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
      _priority = widget.transactionToEdit!.priority;
      _selectedCatId = widget.transactionToEdit!.categoryId;
      _amountController.text = widget.transactionToEdit!.amount.toString();
      _noteController.text = widget.transactionToEdit!.note;
    }
  }

  void _save() async {
    if (_selectedCatId == null || _amountController.text.isEmpty) return;
    final provider = Provider.of<CategoryProvider>(context, listen: false);
    
    double requestedAmount = double.tryParse(_amountController.text) ?? 0;
    if (requestedAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الرجاء إدخال مبلغ صحيح أكبر من صفر'), backgroundColor: Colors.red));
      return; 
    }

    // 🛑 المنطق الذكي للسحب
    if (_type == 'withdraw') {
      double availableInCat = provider.getCategoryBalance(_selectedCatId!);
      
      if (requestedAmount > availableInCat) {
        double shortfall = requestedAmount - availableInCat;
        _showShortfallDialog(provider, _selectedCatId!, availableInCat, shortfall, requestedAmount);
        return; 
      }
    }

    _executeSave(_selectedCatId!, requestedAmount, _type, _priority);
    if (mounted) Navigator.pop(context);
  }

  void _showShortfallDialog(CategoryProvider provider, int currentCatId, double availableInCat, double shortfall, double totalRequested) {
    int? secondCatId;
    final availableCategories = provider.categories.where((c) => c.id != currentCatId && c.id != -1 && provider.getCategoryBalance(c.id!) > 0).toList();

    if (availableCategories.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('الرصيد غير كافٍ'),
          content: Text('الرصيد المتوفر في هذا الصنف هو ${availableInCat.toStringAsFixed(2)} فقط.\nولا يوجد لديك أي صنف آخر يحتوي على رصيد.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('حسناً', style: TextStyle(color: Colors.cyanAccent))),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('سحب ذكي'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('رصيد الصنف الحالي هو ${availableInCat.toStringAsFixed(2)}.\nينقصك: ${shortfall.toStringAsFixed(2)}.'),
              const SizedBox(height: 15),
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'اختر صنفاً آخر للسحب منه'),
                items: availableCategories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                onChanged: (v) => secondCatId = v,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء', style: TextStyle(color: Colors.grey))),
          TextButton(
            onPressed: () {
              if (secondCatId == null) return;
              Navigator.pop(ctx);
              if (availableInCat > 0) _executeSave(currentCatId, availableInCat, 'withdraw', _priority);
              _executeSave(secondCatId!, shortfall, 'withdraw', _priority);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('تأكيد السحب', style: TextStyle(color: Colors.cyanAccent)),
          ),
        ],
      ),
    );
  }

  void _executeSave(int catId, double amount, String type, String priority) async {
    final provider = Provider.of<CategoryProvider>(context, listen: false);
    final cat = provider.categories.firstWhere((c) => c.id == catId, orElse: () => CategoryModel(id: -1, name: 'صندوق التوفير', currency: 'ل.س جديدة', profitType: 'unit', profitValue: 0));

    final tx = TransactionModel(
      id: widget.transactionToEdit?.id,
      categoryId: catId, 
      type: type,
      amount: amount,
      currency: cat.currency, 
      date: DateTime.now(),
      note: _noteController.text, 
      priority: priority,
    );

    if (widget.transactionToEdit == null) {
      await provider.addTransaction(tx);
    } else {
      await provider.updateTransaction(tx);
    }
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
    
    double available = 0;
    if (selectedCat != null) {
      available = provider.getCategoryBalance(selectedCat.id!);
    }
    
    return Scaffold(
      appBar: AppBar(title: Text(widget.transactionToEdit == null ? 'عملية جديدة' : 'تعديل العملية')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(labelText: 'نوع العملية', border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'deposit', child: Text('إيداع / مبيعات')),
                DropdownMenuItem(value: 'withdraw', child: Text('سحب / مصروفات')),
              ],
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<int>(
              value: _selectedCatId,
              decoration: InputDecoration(
                labelText: 'الصنف',
                border: const OutlineInputBorder(),
                helperText: selectedCat != null ? 'الرصيد المتاح: ${available.toStringAsFixed(2)} ${selectedCat.currency}' : null,
                helperStyle: const TextStyle(color: Colors.cyanAccent),
              ),
              items: categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
              onChanged: (v) => setState(() => _selectedCatId = v),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'المبلغ الإجمالي',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(icon: const Icon(Icons.calculate, color: Colors.cyanAccent), onPressed: _openCalculator),
              ),
            ),
            const SizedBox(height: 15),
            if (_type == 'withdraw')
              DropdownButtonFormField<String>(
                value: _priority,
                decoration: const InputDecoration(labelText: 'الأولوية', border: OutlineInputBorder()),
                items: ['ضروريات', 'عادية', 'كماليات'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setState(() => _priority = v!),
              ),
            if (_type == 'deposit')
              TextField(
                controller: _qtyController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'الكمية المباعة (اختياري)', border: OutlineInputBorder()),
              ),
            const SizedBox(height: 15),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'ملاحظات / سبب الحركة', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              onPressed: _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: _type == 'deposit' ? Colors.green : Colors.red, 
                padding: const EdgeInsets.all(15),
              ),
              child: const Text('تأكيد وحفظ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}
